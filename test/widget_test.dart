// Basic smoke test for the RallyOS app.

import 'package:flutter_test/flutter_test.dart';

import 'package:rally_os/main.dart';

void main() {
  testWidgets('Login screen renders', (WidgetTester tester) async {
    await tester.pumpWidget(const RallyOSApp());

    expect(find.text('RallyOS'), findsWidgets);
    expect(find.text('Welcome back'), findsOneWidget);
  });
}
