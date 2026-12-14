import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:finance_tracker/app/app.dart';

void main() {
  setUpAll(() async {
    await initializeDateFormatting('id_ID');
  });

  testWidgets('Dashboard renders correctly', (WidgetTester tester) async {
    await tester.pumpWidget(const FinanceTrackerApp());

    await tester.pumpAndSettle();

    // Dashboard sections.
    expect(find.text('Account Balance'), findsOneWidget);
    expect(find.text('Debts & Loans'), findsWidgets);
    expect(find.text('Recent Transactions'), findsOneWidget);

    // Navigation destinations.
    expect(find.text('Home'), findsOneWidget);
    expect(find.text('Analytics'), findsOneWidget);
    expect(find.text('Savings'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
  });
}
