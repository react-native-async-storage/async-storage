package org.asyncstorage.shared_storage.database

import org.asyncstorage.shared_storage.PlatformContext

@ConsistentCopyVisibility
data class DatabaseFiles
internal constructor(val databaseName: String, private val platformDbDirectory: String) {

    val databaseFileName = databaseName.removeSuffix(".") + ".$EXT_NAME"

    val directoryAbsolutePath: String
        get() = platformDbDirectory.removeSuffix("/") + "/$GROUP_DIR_NAME" + "/databases/$databaseName"

    val fileAbsolutePath: String
        get() = directoryAbsolutePath.removeSuffix("/") + "/$databaseFileName"

    internal val databaseFiles: List<String>
        get() = listOf("", "-wal", "-shm", "-journal").map { fileAbsolutePath + it }

    companion object Companion {
        internal const val EXT_NAME = "sqlite"
        internal const val GROUP_DIR_NAME = "async-storage"
    }
}

expect fun DatabaseFiles.Companion.of(
    context: PlatformContext,
    databaseName: String,
): DatabaseFiles

/** Resolve paths without creating the storage directory or opening Room. */
internal expect fun DatabaseFiles.Companion.resolve(
    context: PlatformContext,
    databaseName: String,
): DatabaseFiles

internal expect fun DatabaseFiles.exists(): Boolean

internal expect fun DatabaseFiles.delete()
