package tests

import java.io.File
import kotlin.test.Test
import kotlin.test.assertFailsWith
import kotlin.test.assertFalse
import kotlin.test.assertNotSame
import kotlin.test.assertTrue
import kotlinx.coroutines.test.runTest
import org.asyncstorage.shared_storage.SharedStorageRegistry
import org.asyncstorage.shared_storage.StorageException
import org.asyncstorage.shared_storage.database.DatabaseFiles
import org.asyncstorage.shared_storage.database.of

class DatabaseFilesTest : TestRunner() {
    @Test
    fun `failed file removal can be retried`() = runTest {
        val context = testContext()
        val registry = SharedStorageRegistry()
        val name = "retry"
        val path = File(DatabaseFiles.of(context, name).fileAbsolutePath)
        val original = registry.getStorage(context, name)
        // An unexpected directory in the database file's place must survive.
        assertTrue(path.mkdirs())
        assertFalse(registry.exists(context, name))
        assertFailsWith<StorageException> { registry.delete(context, name) }
        assertTrue(path.isDirectory)
        assertTrue(path.delete())
        registry.delete(context, name)
        val reopened = registry.getStorage(context, name)
        assertNotSame(original, reopened)
        assertTrue(reopened.getKeys().isEmpty())
        registry.delete(context, name)
    }

    @Test
    fun `lookup creates no directory and deletion removes only SQLite files`() {
        val context = testContext()
        val registry = SharedStorageRegistry()
        val name = "test-files"
        val files = DatabaseFiles.of(context, name)
        val directory = File(files.directoryAbsolutePath)
        assertFalse(registry.exists(context, name))
        registry.delete(context, name)
        assertFalse(directory.exists())

        directory.mkdirs()
        val unrelated = File(directory, "keep.txt").apply { createNewFile() }
        val databaseFiles = listOf("", "-wal", "-shm", "-journal").map {
            File(files.fileAbsolutePath + it).apply { createNewFile() }
        }
        assertTrue(registry.exists(context, name))
        registry.delete(context, name)
        assertTrue(databaseFiles.none { it.exists() })
        assertTrue(unrelated.delete())
        registry.delete(context, name)
        assertFalse(directory.exists())
    }
}
