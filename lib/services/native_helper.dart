import 'dart:typed_data';
import 'package:flutter/services.dart';

class NativeHelper {
  static const MethodChannel _channel =
      MethodChannel('com.zafas.sahulatid/wallpaper_gallery');

  /// Saves an image (as PNG bytes) to the Android gallery/pictures folder
  static Future<bool> saveToGallery(Uint8List bytes, String name) async {
    try {
      final bool? result = await _channel.invokeMethod<bool>('saveToGallery', {
        'bytes': bytes,
        'name': name,
      });
      return result ?? false;
    } on PlatformException catch (e) {
      print("NativeHelper Error (saveToGallery): $e");
      return false;
    }
  }

  /// Reads the device's current lock-screen wallpaper (falls back to system).
  static Future<Uint8List?> getLockScreenWallpaper() async {
    try {
      final Uint8List? result =
          await _channel.invokeMethod<Uint8List>('getLockScreenWallpaper');
      return result;
    } on PlatformException catch (e) {
      print("NativeHelper Error (getLockScreenWallpaper): $e");
      return null;
    } catch (e) {
      print("NativeHelper Error (getLockScreenWallpaper): $e");
      return null;
    }
  }

  /// Composites a transparent QR overlay onto the existing lock wallpaper.
  static Future<bool> setLockScreenWallpaperOverlay({
    required Uint8List overlayBytes,
    required double left,
    required double top,
    required double width,
    required double height,
  }) async {
    try {
      final bool? result =
          await _channel.invokeMethod<bool>('setLockScreenWallpaper', {
        'overlayBytes': overlayBytes,
        'left': left,
        'top': top,
        'width': width,
        'height': height,
      });
      return result ?? false;
    } on PlatformException catch (e) {
      print("NativeHelper Error (setLockScreenWallpaper): $e");
      return false;
    }
  }
}
