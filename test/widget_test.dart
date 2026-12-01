// This is a basic Flutter widget test.

import 'package:flutter_test/flutter_test.dart';
import 'package:kosmanage_app/app/app.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const App());

    // Verify that KosManage title text is present on the login page.
    expect(find.text('KosManage'), findsOneWidget);
  });
}
