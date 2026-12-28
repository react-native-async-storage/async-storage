package tests

import org.asyncstorage.shared_storage.PlatformContext
import org.asyncstorage.shared_storage.SharedStorage

internal expect fun testContext(): PlatformContext

expect open class TestRunner()

expect class StorageUtils() {
    fun getStorage(): SharedStorage

    fun cleanup()
}
