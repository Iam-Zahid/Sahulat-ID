import 'dart:convert';

import '../models/emergency_profile.dart';

class ProfileDisplayField {
  final String label;
  final String value;

  const ProfileDisplayField({required this.label, required this.value});
}

String _titleCaseWords(String input) {
  if (input.trim().isEmpty) return input;
  return input
      .trim()
      .split(RegExp(r'\s+'))
      .map((word) {
        if (word.isEmpty) return word;
        return '${word[0].toUpperCase()}${word.substring(1).toLowerCase()}';
      })
      .join(' ');
}

bool _hasValue(String? value) {
  if (value == null) return false;
  final trimmed = value.trim();
  return trimmed.isNotEmpty && trimmed.toLowerCase() != 'null';
}

/// Pulls a JSON object out of QR text (handles prefixes, suffixes, BOM).
String? extractJsonPayload(String raw) {
  var text = raw.trim();
  if (text.startsWith('\uFEFF')) {
    text = text.substring(1).trim();
  }
  if (text.startsWith('{') && text.endsWith('}')) {
    return text;
  }
  final start = text.indexOf('{');
  final end = text.lastIndexOf('}');
  if (start >= 0 && end > start) {
    return text.substring(start, end + 1);
  }
  return null;
}

/// Parses QR payload JSON into an [EmergencyProfile], or null if invalid.
EmergencyProfile? tryParseEmergencyProfileQr(String raw) {
  final payload = extractJsonPayload(raw);
  if (payload == null) return null;

  try {
    final decoded = json.decode(payload);
    if (decoded is! Map) return null;
    return EmergencyProfile.fromMap(Map<String, dynamic>.from(decoded));
  } catch (_) {
    return null;
  }
}

/// Builds display rows for scanned/stored profiles — only non-empty fields.
List<ProfileDisplayField> buildProfileDisplayFields(EmergencyProfile profile) {
  final fields = <ProfileDisplayField>[];

  if (_hasValue(profile.fullName)) {
    fields.add(ProfileDisplayField(
      label: 'Name',
      value: _titleCaseWords(profile.fullName),
    ));
  }
  if (_hasValue(profile.fatherName)) {
    fields.add(ProfileDisplayField(
      label: 'Father Name',
      value: _titleCaseWords(profile.fatherName),
    ));
  }
  if (_hasValue(profile.phoneNumber)) {
    fields.add(ProfileDisplayField(
      label: 'Phone Number',
      value: profile.phoneNumber.trim(),
    ));
  }
  if (_hasValue(profile.bloodGroup)) {
    fields.add(ProfileDisplayField(
      label: 'Blood Group',
      value: profile.bloodGroup!.trim().toUpperCase(),
    ));
  }
  if (_hasValue(profile.medicalConditions)) {
    fields.add(ProfileDisplayField(
      label: 'Medical Conditions',
      value: profile.medicalConditions!.trim(),
    ));
  }
  if (_hasValue(profile.allergies)) {
    fields.add(ProfileDisplayField(
      label: 'Allergies',
      value: profile.allergies!.trim(),
    ));
  }
  if (_hasValue(profile.backupContact)) {
    fields.add(ProfileDisplayField(
      label: 'Backup Contact',
      value: profile.backupContact.trim(),
    ));
  }

  return fields;
}
