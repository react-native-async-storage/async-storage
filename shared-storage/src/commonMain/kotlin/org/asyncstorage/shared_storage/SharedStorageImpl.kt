package org.asyncstorage.shared_storage

import co.touchlab.kermit.Logger
import kotlinx.coroutines.flow.Flow
import kotlinx.coroutines.flow.MutableStateFlow
import kotlinx.coroutines.flow.distinctUntilChanged
import kotlinx.coroutines.flow.emitAll
import kotlinx.coroutines.flow.flow
import kotlinx.coroutines.flow.map
import kotlinx.coroutines.flow.update
import org.asyncstorage.shared_storage.database.DatabaseFiles
import org.asyncstorage.shared_storage.database.StorageDatabase
import org.asyncstorage.shared_storage.database.StorageEntry

/**
 * Default implementation of [SharedStorage] interface.
 *
 * Storage always returns entries that were requested - if requested `key` is not in database
 * the result is not omitted and Entry(`key`, null) is returned.
 *
 * Note about [getValuesFlow]: Since SQLite database trigger notifications only on table level, not
 * row level, non-observed requested keys will trigger emits. Therefor, flow returned has
 * .distinctUntilChanged to mimic row level update.
 */
internal class SharedStorageImpl(val database: StorageDatabase, files: DatabaseFiles) :
    SharedStorage {

    private val storage = database.storageDao()
    private val log = Logger.withTag("AsyncStorage:${files.databaseName}")
    // Count running calls and flow collectors. A negative count marks a closed handle.
    private val users = MutableStateFlow(0)

    init {
        log.i { "Storage opened at ${files.directoryAbsolutePath}" }
    }

    override suspend fun getValues(keys: List<String>): List<Entry> =
        query { storage.getValues(keys).toRequestedEntry(keys) }

    override fun getValuesFlow(keys: List<String>): Flow<List<Entry>> =
        storage
            .getValuesFlow(keys)
            .map { list -> list.toRequestedEntry(keys) }
            .distinctUntilChanged()
            .catchStorageException(log)
            .whileOpen()

    override suspend fun setValues(entries: List<Entry>): List<Entry> =
        query {
            val values = entries.map(Entry::toStorageEntry)
            storage.setValuesAndGet(values).toRequestedEntry(entries.map { it.key })
        }

    override suspend fun removeValues(keys: List<String>) =
        query { storage.removeValues(keys) }

    override suspend fun getKeys(): List<String> = query { storage.getKeys() }

    override fun getKeysFlow(): Flow<List<String>> =
        storage.getKeysFlow().catchStorageException(log).whileOpen()

    override suspend fun clear() = query { storage.clear() }

    internal fun close() {
        if (!users.compareAndSet(0, -1)) {
            throw StorageException.OtherException("Storage is in use", null)
        }
        database.close()
    }

    private suspend fun <T> query(block: suspend () -> T): T =
        whileOpen { catchStorageException(log, block) }

    private fun <T> Flow<T>.whileOpen(): Flow<T> = flow {
        whileOpen { emitAll(this@whileOpen) }
    }

    private suspend fun <T> whileOpen(block: suspend () -> T): T {
        users.update {
            if (it < 0) throw StorageException.OtherException("Storage is closed", null)
            it + 1
        }
        try {
            return block()
        } finally {
            users.update { it - 1 }
        }
    }

    private fun List<StorageEntry>.toRequestedEntry(keys: List<String>): List<Entry> {
        val lookup = associateBy { it.key }
        return keys.map { key ->
            lookup[key]?.toEntry() ?: Entry(key, null)
        }
    }

}
