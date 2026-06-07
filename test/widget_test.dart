import 'package:flutter_test/flutter_test.dart';
import 'package:helpdesk_ticketing/app.dart';

void main() {
  testWidgets('App should build without errors', (WidgetTester tester) async {
    await tester.pumpWidget(const HelpdeskApp());
    // Verify splash screen loads
    expect(find.text('HelpDesk'), findsOneWidget);
  });
}
