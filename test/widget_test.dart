import 'package:flutter_test/flutter_test.dart';
import 'package:sahulat_id/main.dart';

void main() {
  testWidgets('Splash screen loads test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const SahulatIdApp());

    // Verify that our branding exists.
    expect(find.text('Sahulat ID'), findsAtLeastNWidgets(1));
  });
}
