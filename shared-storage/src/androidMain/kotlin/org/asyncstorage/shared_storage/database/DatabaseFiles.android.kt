package org.asyncstorage.shared_storage.database

import android.content.Context
import java.io.File
import org.asyncstorage.shared_storage.PlatformContext

actual fun DatabaseFiles.Companion.of(
    context: PlatformContext,
    databaseName: String,
): DatabaseFiles = resolve(context, databaseName)

internal actual fun DatabaseFiles.Companion.resolve(
    context: PlatformContext,
    databaseName: String,
): DatabaseFiles = DatabaseFiles(databaseName, getDatabasePath(context))

internal actual fun DatabaseFiles.exists(): Boolean = File(fileAbsolutePath).isFile

internal actual fun DatabaseFiles.delete() {
    val directory = File(directoryAbsolutePath)
    if (!directory.exists()) return
    check(directory.canonicalFile == File(directory.parentFile!!.canonicalFile, databaseName)) {
        "Cannot delete a linked storage directory"
    }
    for (path in databaseFiles) {
        val file = File(path)
        check(!file.exists() || (file.isFile && file.delete())) { "Cannot delete ${file.name}" }
    }
    if (directory.list()?.isEmpty() == true) {
        check(directory.delete()) { "Cannot delete storage directory" }
    }
}

internal fun DatabaseFiles.Companion.ofInMemory(): DatabaseFiles {
    return DatabaseFiles("in-memory", "/")
}

private fun getDatabasePath(ctx: Context): String {
    val parent = ctx.getDatabasePath("temp").parentFile!!
    return parent.absolutePath.removeSuffix("/")
}
