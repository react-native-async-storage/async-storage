package tests

import app.cash.turbine.test
import kotlin.random.Random
import kotlin.test.AfterTest
import kotlin.test.Test
import kotlin.test.assertEquals
import kotlin.test.assertFailsWith
import kotlin.test.assertFalse
import kotlin.test.assertSame
import kotlin.test.assertTrue
import kotlinx.coroutines.flow.first
import kotlinx.coroutines.test.runTest
import org.asyncstorage.shared_storage.Entry
import org.asyncstorage.shared_storage.SharedStorage
import org.asyncstorage.shared_storage.SharedStorageImpl
import org.asyncstorage.shared_storage.SharedStorageRegistry
import org.asyncstorage.shared_storage.StorageException

class StorageLifecycleTest : TestRunner() {
    private val context = testContext()
    private val registry = SharedStorageRegistry()
    private val name = "db${Random.nextInt(1000000)}"
    private val other = "$name-other"

    @AfterTest
    fun cleanup() {
        registry.delete(context, name)
        registry.delete(context, other)
    }

    @Test
    fun `deletion is scoped`() = runTest {
        assertFalse(registry.exists(context, name))
        registry.delete(context, name)
        val first = registry.getStorage(context, name)
        val second = registry.getStorage(context, other)
        val entries = listOf(Entry("key", "value"))
        first.setValues(entries)
        second.setValues(entries)
        assertTrue(registry.exists(context, name))
        first.clear()
        assertTrue(registry.exists(context, name))
        first.setValues(entries)

        registry.delete(context, name)
        registry.delete(context, name)
        assertFalse(registry.exists(context, name))
        assertFailsWith<StorageException> { first.getKeys() }
        assertEquals(entries, second.getValues(listOf("key")))
        assertTrue(registry.getStorage(context, name).getKeys().isEmpty())
        assertTrue(registry.exists(context, name))
    }

    @Test
    fun `deletion works without a cached handle`() = runTest {
        val previous = SharedStorage(context, name) as SharedStorageImpl
        try {
            previous.setValues(listOf(Entry("key", "value")))
        } finally {
            previous.close()
        }
        assertTrue(registry.exists(context, name))
        registry.delete(context, name)
        assertFalse(registry.exists(context, name))
    }

    @Test
    fun `active flow blocks deletion without closing the handle`() = runTest {
        val storage = registry.getStorage(context, name)
        val uncollected = storage.getValuesFlow(listOf("key"))
        storage.getKeysFlow().test {
            awaitItem()
            assertFailsWith<StorageException> { registry.delete(context, name) }
            val retained = registry.getStorage(context, name)
            assertSame(storage, retained)
            val entries = listOf(Entry("key", "still open"))
            retained.setValues(entries)
            assertEquals(entries, storage.getValues(listOf("key")))
            assertTrue(registry.exists(context, name))
            cancelAndIgnoreRemainingEvents()
        }
        registry.delete(context, name)
        assertFailsWith<StorageException> { uncollected.first() }
        assertFalse(registry.exists(context, name))
    }

    @Test
    fun `lifecycle operations reject paths`() {
        for (path in listOf("", ".", "..", "a/b", "a\\b", "a\u0000b")) {
            assertFailsWith<StorageException> { registry.exists(context, path) }
            assertFailsWith<StorageException> { registry.delete(context, path) }
        }
    }
}
