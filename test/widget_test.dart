import 'package:flutter_test/flutter_test.dart';
import 'package:my_first_app/main.dart';

void main() {
  testWidgets('App should render Expense Tracker title',
      (WidgetTester tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle();

    // Verify the app title is shown in the AppBar.
    expect(find.text('Expense Tracker'), findsOneWidget);
  });
}
