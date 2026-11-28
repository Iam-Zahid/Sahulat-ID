import 'dart:async';
import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:intl/intl.dart';
import '../models/emergency_profile.dart';
import '../services/native_helper.dart';

class LockScreenPreviewScreen extends StatefulWidget {
  final EmergencyProfile profile;
  final String qrData;
  final GlobalKey repaintKey;

  const LockScreenPreviewScreen({
    super.key,
    required this.profile,
    required this.qrData,
    required this.repaintKey,
  });

  @override
  State<LockScreenPreviewScreen> createState() =>
      _LockScreenPreviewScreenState();
}

class _LockScreenPreviewScreenState extends State<LockScreenPreviewScreen> {
  final GlobalKey _previewFrameKey = GlobalKey();
  final GlobalKey _overlayRepaintKey = GlobalKey();
  late Timer _clockTimer;
  String _currentTime = "";
  String _currentDate = "";
  bool _isSettingWallpaper = false;
  bool _isLoadingWallpaper = true;
  Uint8List? _deviceWallpaperBytes;
  String? _wallpaperLoadError;

  static const double _previewWidth = 320;
  static const double _previewHeight = 600;

  @override
  void initState() {
    super.initState();
    _updateTime();
    _clockTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      _updateTime();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadDeviceWallpaper();
    });
  }

  Future<void> _loadDeviceWallpaper() async {
    try {
      final bytes = await NativeHelper.getLockScreenWallpaper();
      if (!mounted) return;
      setState(() {
        _deviceWallpaperBytes = bytes;
        _wallpaperLoadError =
            bytes == null ? 'Could not load your lock screen wallpaper.' : null;
        _isLoadingWallpaper = false;
      });
    } catch (e, stack) {
      debugPrint('Lock wallpaper preview failed: $e\n$stack');
      if (!mounted) return;
      setState(() {
        _deviceWallpaperBytes = null;
        _wallpaperLoadError = 'Could not load your lock screen wallpaper.';
        _isLoadingWallpaper = false;
      });
    }
  }

  void _updateTime() {
    final now = DateTime.now();
    final timeFormat = DateFormat('HH:mm');
    final dateFormat = DateFormat('EEEE, MMM d');
    setState(() {
      _currentTime = timeFormat.format(now);
      _currentDate = dateFormat.format(now);
    });
  }

  @override
  void dispose() {
    _clockTimer.cancel();
    super.dispose();
  }

  Map<String, double>? _measureOverlayBounds() {
    final frameContext = _previewFrameKey.currentContext;
    final overlayContext = _overlayRepaintKey.currentContext;
    if (frameContext == null || overlayContext == null) return null;

    final frameBox = frameContext.findRenderObject() as RenderBox?;
    final overlayBox = overlayContext.findRenderObject() as RenderBox?;
    if (frameBox == null || overlayBox == null || !frameBox.hasSize || !overlayBox.hasSize) {
      return null;
    }

    final frameOrigin = frameBox.localToGlobal(Offset.zero);
    final overlayOrigin = overlayBox.localToGlobal(Offset.zero);
    final relativeLeft = overlayOrigin.dx - frameOrigin.dx;
    final relativeTop = overlayOrigin.dy - frameOrigin.dy;

    return {
      'left': relativeLeft / frameBox.size.width,
      'top': relativeTop / frameBox.size.height,
      'width': overlayBox.size.width / frameBox.size.width,
      'height': overlayBox.size.height / frameBox.size.height,
    };
  }

  Future<void> _setWallpaper() async {
    if (_isSettingWallpaper) return;
    setState(() {
      _isSettingWallpaper = true;
    });

    try {
      await Future.delayed(const Duration(milliseconds: 150));

      final bounds = _measureOverlayBounds();
      if (bounds == null) {
        throw Exception('Could not measure QR overlay position');
      }

      final RenderRepaintBoundary? boundary = _overlayRepaintKey.currentContext
          ?.findRenderObject() as RenderRepaintBoundary?;

      if (boundary == null) {
        throw Exception('Could not find overlay RepaintBoundary');
      }

      final ui.Image image = await boundary.toImage(pixelRatio: 3.5);
      final ByteData? byteData =
          await image.toByteData(format: ui.ImageByteFormat.png);

      if (byteData == null) {
        throw Exception('Could not convert overlay image to bytes');
      }

      final Uint8List overlayBytes = byteData.buffer.asUint8List();

      final bool success = await NativeHelper.setLockScreenWallpaperOverlay(
        overlayBytes: overlayBytes,
        left: bounds['left']!,
        top: bounds['top']!,
        width: bounds['width']!,
        height: bounds['height']!,
      );

      if (!mounted) return;

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: const Color(0xFF191F32),
            content: Row(
              children: [
                const Icon(Icons.check_circle_outline, color: Color(0xFFE6C364)),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'QR overlay applied on your lock screen wallpaper!',
                    style: TextStyle(
                      fontFamily: 'DM Sans',
                      color: Colors.white.withOpacity(0.9),
                    ),
                  ),
                ),
              ],
            ),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        );
      } else {
        throw Exception('Native wallpaper overlay failed');
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          backgroundColor: const Color(0xFF93000A),
          content: Row(
            children: [
              const Icon(Icons.error_outline, color: Colors.white),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Failed to apply wallpaper: ${e.toString()}',
                  style: const TextStyle(
                    fontFamily: 'DM Sans',
                    color: Colors.white,
                  ),
                ),
              ),
            ],
          ),
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _isSettingWallpaper = false;
        });
      }
    }
  }

  Widget _buildWallpaperLayer() {
    if (_isLoadingWallpaper) {
      return Container(
        color: const Color(0xFF0E1E45),
        child: const Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: Color(0xFFB2C5FF),
            ),
          ),
        ),
      );
    }

    if (_deviceWallpaperBytes != null) {
      return Image.memory(
        _deviceWallpaperBytes!,
        fit: BoxFit.cover,
        width: double.infinity,
        height: double.infinity,
        gaplessPlayback: true,
        filterQuality: FilterQuality.medium,
        cacheWidth: 720,
        errorBuilder: (_, __, ___) => _buildFallbackWallpaper(),
      );
    }

    return _buildFallbackWallpaper();
  }

  Widget _buildFallbackWallpaper() {
    return Container(
      decoration: const BoxDecoration(
        image: DecorationImage(
          image: AssetImage('assets/images/lock_screen_bg.jpg'),
          fit: BoxFit.cover,
        ),
      ),
      alignment: Alignment.bottomCenter,
      padding: const EdgeInsets.all(12),
      child: _wallpaperLoadError == null
          ? null
          : Text(
              _wallpaperLoadError!,
              textAlign: TextAlign.center,
              style: TextStyle(
                fontFamily: 'DM Sans',
                fontSize: 10,
                color: Colors.white.withOpacity(0.65),
              ),
            ),
    );
  }

  Widget _buildQrOverlayCard() {
    return Container(
      decoration: BoxDecoration(
        color: const Color(0xFF132354).withOpacity(0.45),
        borderRadius: BorderRadius.circular(24.0),
        border: Border.all(
          color: Colors.white.withOpacity(0.12),
          width: 1.0,
        ),
      ),
      padding: const EdgeInsets.all(12.0),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 120,
            height: 120,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12.0),
            ),
            padding: const EdgeInsets.all(6.0),
            child: QrImageView(
              data: widget.qrData,
              version: QrVersions.auto,
              errorCorrectionLevel: QrErrorCorrectLevel.Q,
              size: 110,
              gapless: false,
              eyeStyle: const QrEyeStyle(
                eyeShape: QrEyeShape.square,
                color: Colors.black,
              ),
              dataModuleStyle: const QrDataModuleStyle(
                dataModuleShape: QrDataModuleShape.square,
                color: Colors.black,
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Scan for emergency purpose',
            style: TextStyle(
              fontFamily: 'DM Sans',
              fontSize: 10,
              fontWeight: FontWeight.bold,
              color: Color(0xE6FFFFFF),
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const Color background = Color(0xFF070D1F);
    const Color primaryColor = Color(0xFFB2C5FF);

    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: Stack(
          children: [
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.only(
                  left: 20.0,
                  right: 20.0,
                  top: 12.0,
                  bottom: 12.0,
                ),
                decoration: BoxDecoration(
                  color: background.withOpacity(0.85),
                  border: Border(
                    bottom: BorderSide(
                      color: Colors.white.withOpacity(0.04),
                    ),
                  ),
                ),
                child: Row(
                  children: [
                    IconButton(
                      onPressed: () => Navigator.pop(context),
                      icon: const Icon(
                        Icons.arrow_back,
                        color: Colors.white70,
                      ),
                    ),
                    const SizedBox(width: 8),
                    const Expanded(
                      child: Text(
                        'Emergency Wallpaper Setup',
                        style: TextStyle(
                          fontFamily: 'Nunito Sans',
                          fontSize: 20,
                          fontWeight: FontWeight.w800,
                          color: primaryColor,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            Positioned.fill(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(
                  top: 90.0,
                  bottom: 110.0,
                  left: 24.0,
                  right: 24.0,
                ),
                child: Column(
                  children: [
                    const SizedBox(height: 8),
                    Text(
                      'Preview uses your real lock screen wallpaper. Only the QR card is added when you confirm.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontFamily: 'DM Sans',
                        fontSize: 12,
                        color: Colors.white.withOpacity(0.55),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Center(
                      child: Container(
                        width: _previewWidth,
                        height: _previewHeight,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(44.0),
                          border: Border.all(
                            color: const Color(0xFF2E3448),
                            width: 8.0,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.5),
                              blurRadius: 30,
                              offset: const Offset(0, 15),
                            ),
                          ],
                        ),
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(36.0),
                          child: Stack(
                            key: _previewFrameKey,
                            children: [
                              Positioned.fill(child: _buildWallpaperLayer()),

                              const Positioned(
                                top: 16.0,
                                left: 0,
                                right: 0,
                                child: Icon(
                                  Icons.lock_outline,
                                  color: Colors.white70,
                                  size: 20,
                                ),
                              ),

                              Positioned(
                                top: 70.0,
                                left: 0,
                                right: 0,
                                child: Column(
                                  children: [
                                    Text(
                                      _currentTime,
                                      style: const TextStyle(
                                        fontFamily: 'Nunito Sans',
                                        fontSize: 64,
                                        fontWeight: FontWeight.w800,
                                        color: Colors.white,
                                        height: 1.0,
                                        shadows: [
                                          Shadow(
                                            blurRadius: 8,
                                            color: Colors.black54,
                                          ),
                                        ],
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      _currentDate,
                                      style: TextStyle(
                                        fontFamily: 'DM Sans',
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                        color: Colors.white.withOpacity(0.9),
                                        shadows: const [
                                          Shadow(
                                            blurRadius: 6,
                                            color: Colors.black54,
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),

                              Positioned(
                                bottom: 60.0,
                                left: 20.0,
                                right: 20.0,
                                child: RepaintBoundary(
                                  key: _overlayRepaintKey,
                                  child: _buildQrOverlayCard(),
                                ),
                              ),

                              Positioned(
                                bottom: 8.0,
                                left: 0,
                                right: 0,
                                child: Center(
                                  child: Container(
                                    width: 110,
                                    height: 4,
                                    decoration: BoxDecoration(
                                      color: Colors.white.withOpacity(0.4),
                                      borderRadius: BorderRadius.circular(2.0),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            Positioned(
              bottom: 0,
              left: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(
                    horizontal: 20.0, vertical: 16.0),
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.bottomCenter,
                    end: Alignment.topCenter,
                    colors: [
                      background,
                      background.withOpacity(0.95),
                      Colors.transparent,
                    ],
                    stops: const [0.0, 0.75, 1.0],
                  ),
                ),
                child: Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: Container(
                        height: 52,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14.0),
                          border: Border.all(
                            color: const Color(0xFF2E3448),
                          ),
                        ),
                        child: TextButton(
                          onPressed: () => Navigator.pop(context),
                          style: TextButton.styleFrom(
                            foregroundColor: Colors.white70,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14.0),
                            ),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.close, size: 18),
                              SizedBox(width: 8),
                              Text(
                                'Cancel',
                                style: TextStyle(
                                  fontFamily: 'DM Sans',
                                  fontSize: 15,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      flex: 3,
                      child: Container(
                        height: 52,
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(14.0),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0xFFE6C364).withOpacity(0.2),
                              blurRadius: 10,
                              offset: const Offset(0, 4),
                            ),
                          ],
                        ),
                        child: ElevatedButton(
                          onPressed:
                              _isSettingWallpaper ? null : _setWallpaper,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFE6C364),
                            foregroundColor: const Color(0xFF241A00),
                            disabledBackgroundColor:
                                const Color(0xFFE6C364).withOpacity(0.6),
                            elevation: 0,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14.0),
                            ),
                          ),
                          child: _isSettingWallpaper
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    color: Color(0xFF241A00),
                                    strokeWidth: 2,
                                  ),
                                )
                              : const Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Icon(Icons.check_circle_outline, size: 18),
                                    SizedBox(width: 8),
                                    Text(
                                      'Set Wallpaper',
                                      style: TextStyle(
                                        fontFamily: 'DM Sans',
                                        fontSize: 15,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                  ],
                                ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
