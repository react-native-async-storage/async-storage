package org.asyncstorage.shared_storage

import org.asyncstorage.shared_storage.database.DatabaseFiles
import org.asyncstorage.shared_storage.database.delete
import org.asyncstorage.shared_storage.database.exists
import org.asyncstorage.shared_storage.database.resolve

/**
 * Owns the Room handles shared by native callers and React Native. This cache is not thread-safe.
 * The platform registry must serialize access to it and its RNStorage wrappers under one lock.
 * Deletion can only close handles obtained from this registry. Use the same registry for all
 * access to a database that may be deleted, including native reads and observers.
 */
class SharedStorageRegistry {
    private val storages = mutableMapOf<String, SharedStorageImpl>()

    fun getStorage(context: PlatformContext, databaseName: String): SharedStorage =
        storages.getOrPut(databaseName) { SharedStorage(context, databaseName) as SharedStorageImpl }

    @Throws(StorageException::class)
    fun exists(context: PlatformContext, databaseName: String): Boolean =
        withFiles(context, databaseName) { it.exists() }

    @Throws(StorageException::class)
    fun delete(context: PlatformContext, databaseName: String) {
        withFiles(context, databaseName) { files ->
            storages[databaseName]?.close()
            storages.remove(databaseName)
            files.delete()
        }
    }

    private inline fun <T> withFiles(
        context: PlatformContext,
        name: String,
        block: (DatabaseFiles) -> T,
    ): T {
        try {
            require(name.isNotEmpty() && name != "." && name != ".." && name.none {
                it == '/' || it == '\\' || it == '\u0000'
            }) { "Expected a non-empty database name without path components." }
            return block(DatabaseFiles.resolve(context, name))
        } catch (e: StorageException) {
            throw e
        } catch (e: Exception) {
            throw StorageException.OtherException(e.message ?: "Cannot access database", e)
        }
    }
}
