import 'package:flutter_test/flutter_test.dart';
import 'package:garage_billing/main.dart';

void main() {
  testWidgets('App starts successfully', (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp(isSetupDone: false));
    await tester.pumpAndSettle();
  });
}