import 'package:flutter_test/flutter_test.dart';
import 'package:sahulat_id/utils/emergency_profile_display.dart';

void main() {
  test('parses scanned JSON and hides null/empty fields', () {
    const raw =
        '{"fullName":"zahid hussain","fatherName":"safar uddin","phoneNumber":"03118836088","bloodGroup":null,"medicalConditions":null,"allergies":null,"backupContact":"03118836044"}';

    final profile = tryParseEmergencyProfileQr(raw);
    expect(profile, isNotNull);

    final fields = buildProfileDisplayFields(profile!);
    expect(fields.map((f) => f.label).toList(), [
      'Name',
      'Father Name',
      'Phone Number',
      'Backup Contact',
    ]);
    expect(fields.first.value, 'Zahid Hussain');
    expect(fields[1].value, 'Safar Uddin');
    expect(fields[2].value, '03118836088');
    expect(fields.last.value, '03118836044');
  });

  test('extracts JSON from wrapped QR text and coerces numeric phone', () {
    const raw =
        'SAHULAT_ID:{"fullName":"zahid hussain","phoneNumber":3118836088,"backupContact":"03118836044"}';
    final profile = tryParseEmergencyProfileQr(raw);
    expect(profile, isNotNull);
    expect(profile!.phoneNumber, '3118836088');
    expect(buildProfileDisplayFields(profile).any((f) => f.label == 'Name'),
        isTrue);
  });
}
