import 'package:flutter/material.dart';
import '../models/emergency_profile.dart';
import '../utils/emergency_profile_display.dart';
import '../widgets/emergency_profile_details_card.dart';

class QrScanResultScreen extends StatelessWidget {
  final EmergencyProfile? profile;

  const QrScanResultScreen({super.key, required this.profile});

  @override
  Widget build(BuildContext context) {
    const Color background = Color(0xFF070D1F);
    const Color primaryColor = Color(0xFFB2C5FF);
    final fields =
        profile != null ? buildProfileDisplayFields(profile!) : <ProfileDisplayField>[];
    final bool hasProfile = fields.isNotEmpty;

    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              child: Row(
                children: [
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: const Icon(Icons.arrow_back, color: Colors.white70),
                  ),
                  const SizedBox(width: 8),
                  const Expanded(
                    child: Text(
                      'Emergency Profile',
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
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFF132354),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: const Color(0xFF5B8CFF).withOpacity(0.2),
                        ),
                      ),
                      child: Row(
                        children: [
                          Container(
                            width: 44,
                            height: 44,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: const Color(0xFF5B8CFF).withOpacity(0.15),
                            ),
                            child: Icon(
                              hasProfile ? Icons.emergency : Icons.error_outline,
                              color: hasProfile
                                  ? const Color(0xFFFFB4AB)
                                  : const Color(0xFFFFB4AB),
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Text(
                              hasProfile
                                  ? 'Scanned Sahulat ID emergency QR'
                                  : 'This QR code is not a valid Sahulat ID emergency profile.',
                              style: TextStyle(
                                fontFamily: 'DM Sans',
                                fontSize: 13,
                                color: Colors.white.withOpacity(0.85),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 20),
                    if (hasProfile)
                      EmergencyProfileDetailsCard(fields: fields)
                    else
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(20),
                        decoration: BoxDecoration(
                          color: const Color(0xFF191F32),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                            color: Colors.white.withOpacity(0.08),
                          ),
                        ),
                        child: const Text(
                          'Could not read profile details from this QR code. '
                          'Please scan a Sahulat ID emergency QR generated in this app.',
                          style: TextStyle(
                            fontFamily: 'DM Sans',
                            fontSize: 14,
                            color: Colors.white70,
                            height: 1.4,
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
