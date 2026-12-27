package org.asyncstorage.storage

import android.content.Context
import com.facebook.react.bridge.Promise
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import org.asyncstorage.shared_storage.SharedStorage
import org.asyncstorage.shared_storage.SharedStorageRegistry

/**
 * StorageRegistry is a singleton responsible for managing and providing access to SharedStorage and
 * RNStorage instances in a thread-safe manner.
 */
object StorageRegistry {
    private val storages = SharedStorageRegistry()
    private val rnStorages = mutableMapOf<String, RNStorage>()
    private val scope = CoroutineScope(Dispatchers.IO + SupervisorJob())

    @Synchronized
    fun getRNStorage(ctx: Context, name: String): RNStorage =
        rnStorages.getOrPut(name) { RNStorage(storages.getStorage(ctx, name), name) }

    @Synchronized
    fun getStorage(ctx: Context, name: String): SharedStorage =
        storages.getStorage(ctx, name)

    internal fun storageExists(ctx: Context, name: String, promise: Promise) =
        scope.lunchWithRejection(promise) {
            val exists = synchronized(this) { storages.exists(ctx, name) }
            promise.resolve(exists)
        }

    internal fun deleteStorage(ctx: Context, name: String, promise: Promise) =
        scope.lunchWithRejection(promise) {
            synchronized(this) {
                rnStorages.remove(name)
                storages.delete(ctx, name)
            }
            promise.resolve(null)
        }
}
