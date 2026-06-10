import 'package:flutter_test/flutter_test.dart';

import 'package:muslim_app/main.dart';

void main() {
  testWidgets('Muslim App smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const MuslimApp());

    // Verify the app renders
    expect(find.text('Muslim App'), findsOneWidget);
  });
}
