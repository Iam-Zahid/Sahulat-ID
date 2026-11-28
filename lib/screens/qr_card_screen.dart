import 'dart:typed_data';
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:qr_flutter/qr_flutter.dart';
import '../models/emergency_profile.dart';
import '../services/profile_store.dart';
import '../services/native_helper.dart';
import 'profile_setup_screen.dart';
import 'lock_screen_preview_screen.dart';
import 'qr_scan_screen.dart';

class QRCardScreen extends StatefulWidget {
  const QRCardScreen({super.key});

  @override
  State<QRCardScreen> createState() => _QRCardScreenState();
}

class _QRCardScreenState extends State<QRCardScreen> {
  final GlobalKey _repaintKey = GlobalKey();
  EmergencyProfile? _profile;
  bool _isLoading = true;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    final profile = await ProfileStore.getProfile();
    setState(() {
      _profile = profile;
      _isLoading = false;
    });
  }

  Future<void> _saveToGallery() async {
    if (_isSaving) return;
    setState(() {
      _isSaving = true;
    });

    try {
      // Small delay to ensure render is settled
      await Future.delayed(const Duration(milliseconds: 100));

      final RenderRepaintBoundary? boundary = _repaintKey.currentContext
          ?.findRenderObject() as RenderRepaintBoundary?;

      if (boundary == null) {
        throw Exception("Could not find RepaintBoundary");
      }

      final ui.Image image = await boundary.toImage(pixelRatio: 3.0);
      final ByteData? byteData =
          await image.toByteData(format: ui.ImageByteFormat.png);

      if (byteData == null) {
        throw Exception("Could not convert image to bytes");
      }

      final Uint8List pngBytes = byteData.buffer.asUint8List();
      final String filename =
          "SahulatID_${_profile?.fullName.replaceAll(' ', '_') ?? 'Emergency'}.png";

      final bool success = await NativeHelper.saveToGallery(pngBytes, filename);

      if (!mounted) return;

      if (success) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: const Color(0xFF191F32),
            content: Row(
              children: [
                const Icon(Icons.check_circle_outline, color: Color(0xFFB2C5FF)),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'QR Card successfully saved to gallery!',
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
        throw Exception("MethodChannel returned false");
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
                  'Failed to save to gallery: ${e.toString()}',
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
          _isSaving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        backgroundColor: Color(0xFF070D1F),
        body: Center(
          child: CircularProgressIndicator(color: Color(0xFFB2C5FF)),
        ),
      );
    }

    if (_profile == null) {
      return const ProfileSetupScreen();
    }

    const Color background = Color(0xFF070D1F);
    const Color primaryColor = Color(0xFFB2C5FF);
    const Color primaryContainerColor = Color(0xFF5B8CFF);

    // Format emergency JSON string for dynamic scannable QR Code
    final qrData = _profile!.toJson();

    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: Stack(
          children: [
            // Scrollable main content
            Positioned.fill(
              child: SingleChildScrollView(
                padding: const EdgeInsets.only(
                  left: 20.0,
                  right: 20.0,
                  top: 90.0, // Space for custom header
                  bottom: 24.0,
                ),
                child: Column(
                  children: [
                    const SizedBox(height: 12),

                    // Main Capture-able QR Card wrapped in RepaintBoundary
                    RepaintBoundary(
                      key: _repaintKey,
                      child: Container(
                        width: double.infinity,
                        constraints: const BoxConstraints(maxWidth: 400),
                        decoration: BoxDecoration(
                          color: const Color(0xFF0E1E45),
                          borderRadius: BorderRadius.circular(28.0),
                          border: Border.all(
                            color: const Color(0xFFB2C5FF).withOpacity(0.2),
                            width: 1.0,
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.4),
                              blurRadius: 30,
                              offset: const Offset(0, 15),
                            ),
                          ],
                        ),
                        padding: const EdgeInsets.symmetric(
                            horizontal: 24.0, vertical: 26.0),
                        child: Column(
                          children: [
                            // Card Header
                            const Text(
                              'SAHULAT ID — EMERGENCY PROFILE',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: 'DM Sans',
                                fontSize: 11,
                                fontWeight: FontWeight.bold,
                                color: primaryContainerColor,
                                letterSpacing: 1.5,
                              ),
                            ),
                            const SizedBox(height: 20),

                            // Dynamic QR Image Container
                            Container(
                              width: 250,
                              height: 250,
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(18.0),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.15),
                                    blurRadius: 10,
                                  ),
                                ],
                              ),
                              padding: const EdgeInsets.all(12.0),
                              child: QrImageView(
                                data: qrData,
                                version: QrVersions.auto,
                                errorCorrectionLevel: QrErrorCorrectLevel.Q,
                                size: 230,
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
                            const SizedBox(height: 20),

                            // Personal Information
                            Text(
                              _profile!.fullName,
                              style: const TextStyle(
                                fontFamily: 'Nunito Sans',
                                fontSize: 24,
                                fontWeight: FontWeight.w800,
                                color: Colors.white,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              "S/O ${_profile!.fatherName} • ${_profile!.phoneNumber}",
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontFamily: 'DM Sans',
                                fontSize: 13,
                                color: Colors.white.withOpacity(0.6),
                              ),
                            ),
                            const SizedBox(height: 20),

                            // Medical Chips Flow
                            Wrap(
                              alignment: WrapAlignment.center,
                              spacing: 8.0,
                              runSpacing: 8.0,
                              children: [
                                // Blood Group Chip
                                if (_profile!.bloodGroup != null)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFFFB4AB)
                                          .withOpacity(0.1),
                                      border: Border.all(
                                        color: const Color(0xFFFFB4AB)
                                            .withOpacity(0.3),
                                      ),
                                      borderRadius: BorderRadius.circular(99),
                                    ),
                                    child: const Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          Icons.water_drop,
                                          color: Color(0xFFFFB4AB),
                                          size: 14,
                                        ),
                                        SizedBox(width: 6),
                                        Text(
                                          'B+', // Matches display from HTML
                                          style: TextStyle(
                                            fontFamily: 'DM Sans',
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFFFFB4AB),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                // Medical Condition Chip
                                if (_profile!.medicalConditions != null)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: primaryColor.withOpacity(0.1),
                                      border: Border.all(
                                        color: primaryColor.withOpacity(0.3),
                                      ),
                                      borderRadius: BorderRadius.circular(99),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          Icons.medical_services_outlined,
                                          color: primaryColor,
                                          size: 14,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          _profile!.medicalConditions!,
                                          style: const TextStyle(
                                            fontFamily: 'DM Sans',
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                            color: primaryColor,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),

                                // Allergies Chip
                                if (_profile!.allergies != null)
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 12, vertical: 6),
                                    decoration: BoxDecoration(
                                      color: const Color(0xFFE6C364)
                                          .withOpacity(0.1),
                                      border: Border.all(
                                        color: const Color(0xFFE6C364)
                                            .withOpacity(0.3),
                                      ),
                                      borderRadius: BorderRadius.circular(99),
                                    ),
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        const Icon(
                                          Icons.warning_amber_outlined,
                                          color: Color(0xFFE6C364),
                                          size: 14,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          _profile!.allergies!,
                                          style: const TextStyle(
                                            fontFamily: 'DM Sans',
                                            fontSize: 11,
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFFE6C364),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                              ],
                            ),
                            const SizedBox(height: 24),

                            // Divider
                            Container(
                              width: double.infinity,
                              height: 1,
                              color: Colors.white.withOpacity(0.08),
                            ),
                            const SizedBox(height: 14),

                            // Footer Warning
                            const Text(
                              'Scan this QR in an emergency situation',
                              style: TextStyle(
                                fontFamily: 'DM Sans',
                                fontSize: 12,
                                fontStyle: FontStyle.italic,
                                color: Colors.white38,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 36),

                    // Action Buttons Container
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 400),
                      child: Column(
                        children: [
                          // Save to Gallery Button
                          GestureDetector(
                            onTap: _isSaving ? null : _saveToGallery,
                            child: Container(
                              height: 80,
                              decoration: BoxDecoration(
                                color: const Color(0xFF132354),
                                borderRadius: BorderRadius.circular(16.0),
                                border: Border.all(
                                  color: const Color(0xFF5B8CFF).withOpacity(0.15),
                                ),
                              ),
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 20),
                              child: Row(
                                children: [
                                  Container(
                                    width: 44,
                                    height: 44,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: const Color(0xFF5B8CFF)
                                          .withOpacity(0.1),
                                    ),
                                    child: _isSaving
                                        ? const Center(
                                            child: SizedBox(
                                              width: 20,
                                              height: 20,
                                              child:
                                                  CircularProgressIndicator(
                                                color: Color(0xFF5B8CFF),
                                                strokeWidth: 2,
                                              ),
                                            ),
                                          )
                                        : const Icon(
                                            Icons.download,
                                            color: Color(0xFFB2C5FF),
                                          ),
                                  ),
                                  const SizedBox(width: 16),
                                  const Expanded(
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Save to Gallery',
                                          style: TextStyle(
                                            fontFamily: 'DM Sans',
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                          ),
                                        ),
                                        SizedBox(height: 2),
                                        Text(
                                          'Store an offline copy on your phone',
                                          style: TextStyle(
                                            fontFamily: 'DM Sans',
                                            fontSize: 11,
                                            color: Colors.white38,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Scan Emergency QR (for responders / testing)
                          GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => const QrScanScreen(),
                                ),
                              );
                            },
                            child: Container(
                              height: 80,
                              decoration: BoxDecoration(
                                color: const Color(0xFF191F32),
                                borderRadius: BorderRadius.circular(16.0),
                                border: Border.all(
                                  color: Colors.white.withOpacity(0.08),
                                ),
                              ),
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 20),
                              child: Row(
                                children: [
                                  Container(
                                    width: 44,
                                    height: 44,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: const Color(0xFFFFB4AB)
                                          .withOpacity(0.12),
                                    ),
                                    child: const Icon(
                                      Icons.qr_code_scanner,
                                      color: Color(0xFFFFB4AB),
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  const Expanded(
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Scan Emergency QR',
                                          style: TextStyle(
                                            fontFamily: 'DM Sans',
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            color: Colors.white,
                                          ),
                                        ),
                                        SizedBox(height: 2),
                                        Text(
                                          'Read and view formatted profile info',
                                          style: TextStyle(
                                            fontFamily: 'DM Sans',
                                            fontSize: 11,
                                            color: Colors.white38,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 16),

                          // Set as Lock Screen (Routes to Lock Screen Preview)
                          GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => LockScreenPreviewScreen(
                                    profile: _profile!,
                                    qrData: qrData,
                                    repaintKey: _repaintKey,
                                  ),
                                ),
                              );
                            },
                            child: Container(
                              height: 80,
                              decoration: BoxDecoration(
                                gradient: const LinearGradient(
                                  colors: [
                                    Color(0xFF5B8CFF),
                                    Color(0xFF4D93FF),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(16.0),
                                boxShadow: [
                                  BoxShadow(
                                    color: const Color(0xFF5B8CFF)
                                        .withOpacity(0.2),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 20),
                              child: Row(
                                children: [
                                  Container(
                                    width: 44,
                                    height: 44,
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Colors.white.withOpacity(0.2),
                                    ),
                                    child: const Icon(
                                      Icons.wallpaper,
                                      color: Colors.white,
                                    ),
                                  ),
                                  const SizedBox(width: 16),
                                  const Expanded(
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          'Set as Lock Screen',
                                          style: TextStyle(
                                            fontFamily: 'DM Sans',
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFF002565),
                                          ),
                                        ),
                                        SizedBox(height: 2),
                                        Text(
                                          'Keep medical info visible when locked',
                                          style: TextStyle(
                                            fontFamily: 'DM Sans',
                                            fontSize: 11,
                                            color: Color(0xFF002565),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // Privacy Footer
                    const SizedBox(height: 36),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.lock_outline,
                          size: 14,
                          color: Colors.white.withOpacity(0.4),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          'All data is stored offline on your device only',
                          style: TextStyle(
                            fontFamily: 'DM Sans',
                            fontSize: 11,
                            color: Colors.white.withOpacity(0.4),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),

            // Fixed Top App Bar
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
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
                      onPressed: () {
                        // Allow user to navigate back to setup to edit/modify profile details
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (context) => const ProfileSetupScreen()),
                        );
                      },
                      icon: const Icon(
                        Icons.edit,
                        color: Colors.white54,
                      ),
                    ),
                    const Text(
                      'Emergency QR Card',
                      style: TextStyle(
                        fontFamily: 'Nunito Sans',
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: primaryColor,
                      ),
                    ),
                    IconButton(
                      onPressed: () async {
                        // Clear profile and go to setup (logout/reset button)
                        final confirm = await showDialog<bool>(
                          context: context,
                          builder: (context) => AlertDialog(
                            backgroundColor: const Color(0xFF191F32),
                            title: const Text(
                              'Delete Profile',
                              style: TextStyle(color: Colors.white),
                            ),
                            content: const Text(
                              'Are you sure you want to delete this emergency profile? This action is irreversible.',
                              style: TextStyle(color: Colors.white70),
                            ),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context, false),
                                child: const Text('Cancel'),
                              ),
                              TextButton(
                                onPressed: () => Navigator.pop(context, true),
                                child: const Text(
                                  'Delete',
                                  style: TextStyle(color: Colors.redAccent),
                                ),
                              ),
                            ],
                          ),
                        );
                        if (confirm == true) {
                          await ProfileStore.clearProfile();
                          if (!mounted) return;
                          Navigator.pushAndRemoveUntil(
                            context,
                            MaterialPageRoute(
                                builder: (context) =>
                                    const ProfileSetupScreen()),
                            (route) => false,
                          );
                        }
                      },
                      icon: const Icon(
                        Icons.delete_outline,
                        color: Colors.white54,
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
