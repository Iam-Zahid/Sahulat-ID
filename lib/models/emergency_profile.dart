import 'dart:convert';

class EmergencyProfile {
  final String fullName;
  final String fatherName;
  final String phoneNumber;
  final String? bloodGroup;
  final String? medicalConditions;
  final String? allergies;
  final String backupContact;

  EmergencyProfile({
    required this.fullName,
    required this.fatherName,
    required this.phoneNumber,
    this.bloodGroup,
    this.medicalConditions,
    this.allergies,
    required this.backupContact,
  });

  Map<String, dynamic> toMap() {
    return {
      'fullName': fullName,
      'fatherName': fatherName,
      'phoneNumber': phoneNumber,
      'bloodGroup': bloodGroup,
      'medicalConditions': medicalConditions,
      'allergies': allergies,
      'backupContact': backupContact,
    };
  }

  factory EmergencyProfile.fromMap(Map<String, dynamic> map) {
    String? optionalString(dynamic value) {
      if (value == null) return null;
      final text = value.toString().trim();
      if (text.isEmpty || text.toLowerCase() == 'null') return null;
      return text;
    }

    String requiredString(dynamic value) {
      if (value == null) return '';
      return value.toString().trim();
    }

    return EmergencyProfile(
      fullName: requiredString(
        map['fullName'] ?? map['name'] ?? map['full_name'],
      ),
      fatherName: requiredString(
        map['fatherName'] ?? map['father_name'] ?? map['fathersName'],
      ),
      phoneNumber: requiredString(
        map['phoneNumber'] ?? map['phone'] ?? map['phone_number'],
      ),
      bloodGroup: optionalString(map['bloodGroup'] ?? map['blood_group']),
      medicalConditions: optionalString(
        map['medicalConditions'] ?? map['medical_conditions'],
      ),
      allergies: optionalString(map['allergies']),
      backupContact: requiredString(
        map['backupContact'] ?? map['backup_contact'] ?? map['backupPhone'],
      ),
    );
  }

  String toJson() => json.encode(toMap());

  factory EmergencyProfile.fromJson(String source) =>
      EmergencyProfile.fromMap(json.decode(source));
}
