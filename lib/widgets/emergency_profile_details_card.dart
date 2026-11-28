import 'package:flutter/material.dart';
import '../utils/emergency_profile_display.dart';

class EmergencyProfileDetailsCard extends StatelessWidget {
  final List<ProfileDisplayField> fields;

  const EmergencyProfileDetailsCard({super.key, required this.fields});

  @override
  Widget build(BuildContext context) {
    if (fields.isEmpty) {
      return Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: const Color(0xFF191F32),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.white.withOpacity(0.08)),
        ),
        child: const Text(
          'No emergency profile details were found in this QR code.',
          style: TextStyle(
            fontFamily: 'DM Sans',
            fontSize: 14,
            color: Colors.white70,
          ),
        ),
      );
    }

    return Container(
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF0E1E45),
        borderRadius: BorderRadius.circular(24),
        border: Border.all(
          color: const Color(0xFFB2C5FF).withOpacity(0.2),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.35),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < fields.length; i++) ...[
            if (i > 0) const SizedBox(height: 14),
            _ProfileFieldLine(field: fields[i]),
          ],
        ],
      ),
    );
  }
}

class _ProfileFieldLine extends StatelessWidget {
  final ProfileDisplayField field;

  const _ProfileFieldLine({required this.field});

  @override
  Widget build(BuildContext context) {
    return RichText(
      text: TextSpan(
        style: const TextStyle(
          fontFamily: 'DM Sans',
          fontSize: 15,
          height: 1.45,
          color: Colors.white,
        ),
        children: [
          TextSpan(
            text: '${field.label}: ',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: Colors.white.withOpacity(0.55),
            ),
          ),
          TextSpan(
            text: field.value,
            style: const TextStyle(
              fontFamily: 'Nunito Sans',
              fontSize: 16,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
