package com.swipclean.swipclean

import android.app.Activity
import android.content.ContentResolver
import android.content.ContentUris
import android.content.Intent
import android.graphics.Bitmap
import android.net.Uri
import android.os.Bundle
import android.provider.MediaStore
import android.util.Size
import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodCall
import io.flutter.plugin.common.MethodChannel
import java.io.ByteArrayOutputStream
import java.util.concurrent.Executors

private const val REQUEST_CODE = 4242

class MainActivity : FlutterActivity() {
    private val worker = Executors.newFixedThreadPool(2)
    private var pending: MethodChannel.Result? = null

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, "swipclean/media")
            .setMethodCallHandler { call, result ->
                when (call.method) {
                    "listMedia" -> background(result) { listMedia() }
                    "sizes" -> background(result) { sizes(call.argument<List<String>>("ids")!!) }
                    "listTrash" -> background(result) { listTrash() }
                    "thumbnail" -> background(result) { thumbnail(call) }
                    "request" -> request(call, result)
                    else -> result.notImplemented()
                }
            }
    }

    private fun background(result: MethodChannel.Result, work: () -> Any?) {
        worker.execute {
            try {
                val value = work()
                runOnUiThread { result.success(value) }
            } catch (e: Exception) {
                runOnUiThread { result.error("media", e.message, null) }
            }
        }
    }

    private fun uri(id: String, video: Boolean): Uri = ContentUris.withAppendedId(
        if (video) MediaStore.Video.Media.getContentUri(MediaStore.VOLUME_EXTERNAL)
        else MediaStore.Images.Media.getContentUri(MediaStore.VOLUME_EXTERNAL),
        id.toLong()
    )

    private val files: Uri
        get() = MediaStore.Files.getContentUri(MediaStore.VOLUME_EXTERNAL)

    /**
     * One cursor over the whole library, without touching any file.
     * Nine values per item, in the order expected by MediaChannel.listMedia.
     */
    private fun listMedia(): LongArray {
        val type = MediaStore.Files.FileColumns.MEDIA_TYPE
        val video = MediaStore.Files.FileColumns.MEDIA_TYPE_VIDEO
        val columns = arrayOf(
            MediaStore.MediaColumns._ID,
            type,
            MediaStore.MediaColumns.DATE_TAKEN,
            MediaStore.MediaColumns.DATE_ADDED,
            MediaStore.MediaColumns.DATE_MODIFIED,
            MediaStore.MediaColumns.DURATION,
            MediaStore.MediaColumns.WIDTH,
            MediaStore.MediaColumns.HEIGHT,
            MediaStore.MediaColumns.ORIENTATION
        )
        val selection = "$type IN (${MediaStore.Files.FileColumns.MEDIA_TYPE_IMAGE},$video)"
        return contentResolver.query(files, columns, selection, null, null)?.use { c ->
            val out = LongArray(c.count * columns.size)
            var row = 0
            while (c.moveToNext()) {
                for (column in columns.indices) out[row + column] = c.getLong(column)
                out[row + 1] = if (out[row + 1] == video.toLong()) 1L else 0L
                row += columns.size
            }
            out
        } ?: LongArray(0)
    }

    private fun sizes(ids: List<String>): Map<String, Long> {
        val out = HashMap<String, Long>()
        for (chunk in ids.chunked(500)) {
            val marks = chunk.joinToString(",") { "?" }
            contentResolver.query(
                files,
                arrayOf(MediaStore.MediaColumns._ID, MediaStore.MediaColumns.SIZE),
                "${MediaStore.MediaColumns._ID} IN ($marks)",
                chunk.toTypedArray(),
                null
            )?.use { c ->
                while (c.moveToNext()) out[c.getString(0)] = c.getLong(1)
            }
        }
        return out
    }

    private fun listTrash(): List<Map<String, Any>> {
        val type = MediaStore.Files.FileColumns.MEDIA_TYPE
        val args = Bundle().apply {
            putInt(MediaStore.QUERY_ARG_MATCH_TRASHED, MediaStore.MATCH_ONLY)
            putString(
                ContentResolver.QUERY_ARG_SQL_SELECTION,
                "$type IN (${MediaStore.Files.FileColumns.MEDIA_TYPE_IMAGE}," +
                    "${MediaStore.Files.FileColumns.MEDIA_TYPE_VIDEO})"
            )
            putString(
                ContentResolver.QUERY_ARG_SQL_SORT_ORDER,
                "${MediaStore.MediaColumns.DATE_EXPIRES} DESC"
            )
        }
        val out = ArrayList<Map<String, Any>>()
        contentResolver.query(
            files,
            arrayOf(MediaStore.MediaColumns._ID, type, MediaStore.MediaColumns.SIZE),
            args,
            null
        )?.use { c ->
            while (c.moveToNext()) {
                out.add(
                    mapOf(
                        "id" to c.getString(0),
                        "video" to (c.getInt(1) == MediaStore.Files.FileColumns.MEDIA_TYPE_VIDEO),
                        "size" to c.getLong(2)
                    )
                )
            }
        }
        return out
    }

    private fun thumbnail(call: MethodCall): ByteArray {
        val bitmap = contentResolver.loadThumbnail(
            uri(call.argument<String>("id")!!, call.argument<Boolean>("video")!!),
            Size(320, 320),
            null
        )
        return ByteArrayOutputStream().also {
            bitmap.compress(Bitmap.CompressFormat.JPEG, 85, it)
        }.toByteArray()
    }

    private fun request(call: MethodCall, result: MethodChannel.Result) {
        if (pending != null) {
            result.error("busy", "A request is already in progress", null)
            return
        }
        try {
            val ids = call.argument<List<String>>("ids")!!
            val videos = call.argument<List<Boolean>>("videos")!!
            val uris = ids.indices.map { uri(ids[it], videos[it]) }
            val intent = when (call.argument<String>("action")) {
                "trash" -> MediaStore.createTrashRequest(contentResolver, uris, true)
                "restore" -> MediaStore.createTrashRequest(contentResolver, uris, false)
                "delete" -> MediaStore.createDeleteRequest(contentResolver, uris)
                else -> throw IllegalArgumentException("unknown action")
            }
            pending = result
            startIntentSenderForResult(intent.intentSender, REQUEST_CODE, null, 0, 0, 0)
        } catch (e: Exception) {
            pending = null
            result.error("media", e.message, null)
        }
    }

    override fun onActivityResult(requestCode: Int, resultCode: Int, data: Intent?) {
        if (requestCode == REQUEST_CODE) {
            pending?.success(resultCode == Activity.RESULT_OK)
            pending = null
            return
        }
        super.onActivityResult(requestCode, resultCode, data)
    }
}
