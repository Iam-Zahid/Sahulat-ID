package com.zafas.sahulatid.sahulat_id

import io.flutter.embedding.android.FlutterActivity
import io.flutter.embedding.engine.FlutterEngine
import io.flutter.plugin.common.MethodChannel
import android.app.WallpaperManager
import android.content.ContentValues
import android.graphics.Bitmap
import android.graphics.BitmapFactory
import android.graphics.Canvas
import android.graphics.Paint
import android.graphics.Rect
import android.graphics.drawable.BitmapDrawable
import android.graphics.drawable.Drawable
import android.os.Build
import android.provider.MediaStore
import java.io.ByteArrayOutputStream
import kotlin.math.max
import kotlin.math.min

class MainActivity : FlutterActivity() {
    private val CHANNEL = "com.zafas.sahulatid/wallpaper_gallery"

    companion object {
        private const val PREVIEW_MAX_DIMENSION = 720
        private const val WALLPAPER_JPEG_QUALITY = 88
    }

    override fun configureFlutterEngine(flutterEngine: FlutterEngine) {
        super.configureFlutterEngine(flutterEngine)
        MethodChannel(flutterEngine.dartExecutor.binaryMessenger, CHANNEL).setMethodCallHandler { call, result ->
            try {
                when (call.method) {
                    "saveToGallery" -> {
                        val bytes = call.argument<ByteArray>("bytes")
                        val name = call.argument<String>("name")
                        if (bytes != null && name != null) {
                            val success = saveImageToGallery(bytes, name)
                            if (success) {
                                result.success(true)
                            } else {
                                result.error("SAVE_FAILED", "Failed to save image to gallery", null)
                            }
                        } else {
                            result.error("INVALID_ARGUMENTS", "Missing arguments bytes or name", null)
                        }
                    }
                    "getLockScreenWallpaper" -> {
                        val bytes = getLockScreenWallpaperBytes(PREVIEW_MAX_DIMENSION)
                        if (bytes != null) {
                            result.success(bytes)
                        } else {
                            result.error(
                                "WALLPAPER_READ_FAILED",
                                "Could not read the device lock screen wallpaper",
                                null
                            )
                        }
                    }
                    "setLockScreenWallpaper" -> {
                        val overlayBytes = call.argument<ByteArray>("overlayBytes")
                        val left = call.argument<Double>("left")
                        val top = call.argument<Double>("top")
                        val width = call.argument<Double>("width")
                        val height = call.argument<Double>("height")
                        if (overlayBytes != null && left != null && top != null && width != null && height != null) {
                            val success = setLockScreenWallpaperWithOverlay(
                                overlayBytes,
                                left.toFloat(),
                                top.toFloat(),
                                width.toFloat(),
                                height.toFloat()
                            )
                            if (success) {
                                result.success(true)
                            } else {
                                result.error(
                                    "WALLPAPER_FAILED",
                                    "Failed to apply QR overlay on lock screen wallpaper",
                                    null
                                )
                            }
                        } else {
                            result.error("INVALID_ARGUMENTS", "Missing overlay bytes or layout bounds", null)
                        }
                    }
                    else -> {
                        result.notImplemented()
                    }
                }
            } catch (e: Exception) {
                e.printStackTrace()
                result.error("NATIVE_ERROR", e.message, null)
            }
        }
    }

    private fun saveImageToGallery(bytes: ByteArray, name: String): Boolean {
        val resolver = contentResolver
        val contentValues = ContentValues().apply {
            put(MediaStore.MediaColumns.DISPLAY_NAME, name)
            put(MediaStore.MediaColumns.MIME_TYPE, "image/png")
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                put(MediaStore.MediaColumns.RELATIVE_PATH, "Pictures/SahulatID")
                put(MediaStore.MediaColumns.IS_PENDING, 1)
            }
        }

        val imageUri = resolver.insert(MediaStore.Images.Media.EXTERNAL_CONTENT_URI, contentValues)
            ?: return false

        return try {
            resolver.openOutputStream(imageUri)?.use { out ->
                out.write(bytes)
            }
            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.Q) {
                contentValues.clear()
                contentValues.put(MediaStore.MediaColumns.IS_PENDING, 0)
                resolver.update(imageUri, contentValues, null, null)
            }
            true
        } catch (e: Exception) {
            e.printStackTrace()
            try {
                resolver.delete(imageUri, null, null)
            } catch (ignored: Exception) {}
            false
        }
    }

    private fun getLockScreenWallpaperBytes(maxDimension: Int): ByteArray? {
        val bitmap = getLockScreenWallpaperBitmap(maxDimension) ?: return null
        return bitmapToJpegBytes(bitmap)
    }

    private fun getLockScreenWallpaperBitmap(maxDimension: Int): Bitmap? {
        return try {
            val wallpaperManager = WallpaperManager.getInstance(applicationContext)
            val drawable: Drawable? = if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                wallpaperManager.getDrawable(WallpaperManager.FLAG_LOCK)
                    ?: wallpaperManager.getDrawable(WallpaperManager.FLAG_SYSTEM)
            } else {
                wallpaperManager.drawable
            }
            drawable?.let { drawable ->
                val bitmap = drawableToBitmap(drawable)
                scaleBitmapDown(bitmap, maxDimension)
            }
        } catch (e: SecurityException) {
            e.printStackTrace()
            null
        } catch (e: OutOfMemoryError) {
            e.printStackTrace()
            null
        } catch (e: Exception) {
            e.printStackTrace()
            null
        }
    }

    private fun drawableToBitmap(drawable: Drawable): Bitmap {
        if (drawable is BitmapDrawable) {
            val source = drawable.bitmap
            if (source != null) {
                return ensureSoftwareBitmap(source)
            }
        }

        val metrics = resources.displayMetrics
        val width = if (drawable.intrinsicWidth > 0) drawable.intrinsicWidth else metrics.widthPixels
        val height = if (drawable.intrinsicHeight > 0) drawable.intrinsicHeight else metrics.heightPixels
        val bitmap = Bitmap.createBitmap(width, height, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(bitmap)
        drawable.setBounds(0, 0, canvas.width, canvas.height)
        drawable.draw(canvas)
        return bitmap
    }

    private fun ensureSoftwareBitmap(bitmap: Bitmap): Bitmap {
        if (bitmap.config != Bitmap.Config.HARDWARE) {
            return bitmap.copy(Bitmap.Config.ARGB_8888, true)
        }
        val converted = Bitmap.createBitmap(bitmap.width, bitmap.height, Bitmap.Config.ARGB_8888)
        val canvas = Canvas(converted)
        canvas.drawBitmap(bitmap, 0f, 0f, null)
        return converted
    }

    private fun scaleBitmapDown(bitmap: Bitmap, maxDimension: Int): Bitmap {
        val largestSide = max(bitmap.width, bitmap.height)
        if (largestSide <= maxDimension) {
            return bitmap
        }

        val scale = maxDimension.toFloat() / largestSide.toFloat()
        val targetWidth = max(1, (bitmap.width * scale).toInt())
        val targetHeight = max(1, (bitmap.height * scale).toInt())
        return Bitmap.createScaledBitmap(bitmap, targetWidth, targetHeight, true)
    }

    private fun setLockScreenWallpaperWithOverlay(
        overlayBytes: ByteArray,
        leftFrac: Float,
        topFrac: Float,
        widthFrac: Float,
        heightFrac: Float
    ): Boolean {
        return try {
            val wallpaperManager = WallpaperManager.getInstance(applicationContext)
            val base = getLockScreenWallpaperBitmap(
                max(
                    wallpaperManager.desiredMinimumWidth,
                    PREVIEW_MAX_DIMENSION
                ).coerceAtMost(2160)
            ) ?: return false
            val overlay = BitmapFactory.decodeByteArray(overlayBytes, 0, overlayBytes.size) ?: return false

            val composited = base.copy(Bitmap.Config.ARGB_8888, true)
            val canvas = Canvas(composited)
            val paint = Paint(Paint.ANTI_ALIAS_FLAG or Paint.FILTER_BITMAP_FLAG)

            val left = (leftFrac * composited.width).toInt().coerceIn(0, composited.width)
            val top = (topFrac * composited.height).toInt().coerceIn(0, composited.height)
            val overlayWidth = (widthFrac * composited.width).toInt().coerceAtLeast(1)
            val overlayHeight = (heightFrac * composited.height).toInt().coerceAtLeast(1)
            val right = min(left + overlayWidth, composited.width)
            val bottom = min(top + overlayHeight, composited.height)
            val dstRect = Rect(left, top, right, bottom)

            canvas.drawBitmap(overlay, null, dstRect, paint)

            if (Build.VERSION.SDK_INT >= Build.VERSION_CODES.N) {
                wallpaperManager.setBitmap(composited, null, true, WallpaperManager.FLAG_LOCK)
            } else {
                wallpaperManager.setBitmap(composited)
            }
            true
        } catch (e: Exception) {
            e.printStackTrace()
            false
        }
    }

    private fun bitmapToJpegBytes(bitmap: Bitmap): ByteArray {
        val stream = ByteArrayOutputStream()
        bitmap.compress(Bitmap.CompressFormat.JPEG, WALLPAPER_JPEG_QUALITY, stream)
        return stream.toByteArray()
    }
}
