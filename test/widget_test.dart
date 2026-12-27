import 'package:finance_tracker/app/app.dart';
import 'package:finance_tracker/app/formatters.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'package:finance_tracker/app/app_shell.dart';
import 'package:finance_tracker/core/providers/finance_provider.dart';
import 'package:provider/provider.dart';

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await initializeDateFormatting('id_ID', null);
    await initializeDateFormatting('en_US', null);
  });

  setUp(() {
    // Reset currency before each test so tests don't leak state.
    appCurrency.value = AppCurrency.idr;
  });

  testWidgets('App launches on Home tab with dashboard content', (
    tester,
  ) async {
    await tester.pumpWidget(const FinanceTrackerApp());
    await tester.pumpAndSettle();

    // Greeting reflects kMockUser.firstName.
    expect(find.textContaining('Hello,'), findsWidgets);
    expect(find.textContaining('Michael'), findsWidgets);

    // Dashboard hero + bottom nav.
    expect(find.text('Total Balance'), findsOneWidget);
    expect(find.text('Home'), findsWidgets);
    expect(find.text('Analytics'), findsWidgets);
    expect(find.text('Savings'), findsWidgets);
    expect(find.text('Debts'), findsWidgets);
    expect(find.text('Settings'), findsWidgets);
  });

  testWidgets('All five tabs navigate without throwing', (tester) async {
    await tester.pumpWidget(const FinanceTrackerApp());
    await tester.pumpAndSettle();

    for (final tab in const [
      'Analytics',
      'Savings',
      'Debts',
      'Settings',
      'Home',
    ]) {
      // Tap the nav label; ignore the screen title that appears after tapping.
      await tester.tap(find.text(tab).first);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'Tab $tab threw');
    }
  });

  testWidgets('Currency toggle in Settings updates displayed amounts', (
    tester,
  ) async {
    await tester.pumpWidget(const FinanceTrackerApp());
    await tester.pumpAndSettle();

    // IDR default — Dashboard shows "Rp " prefix.
    expect(find.textContaining('Rp '), findsWidgets);

    // Go to Settings.
    await tester.tap(find.text('Settings').first);
    await tester.pumpAndSettle();

    // The USD pill sits below the 800x600 test viewport fold — scroll it
    // into view before tapping.
    await tester.ensureVisible(find.text('USD'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('USD'));
    await tester.pumpAndSettle();

    // Let the confirmation SnackBar expire so it can't obscure the nav bar.
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    // Back to Home — amounts should now use $.
    await tester.tap(find.text('Home').first);
    await tester.pumpAndSettle();
    expect(find.textContaining(r'$'), findsWidgets);
  });

    testWidgets('FinanceProvider is available via context when passed in', (
    tester,
  ) async {
    final provider = FinanceProvider();
    addTearDown(provider.dispose);

    await tester.pumpWidget(FinanceTrackerApp(financeProvider: provider));
    await tester.pumpAndSettle();

    final ctx = tester.element(find.byType(AppShell));
    final resolved = Provider.of<FinanceProvider>(ctx, listen: false);
    expect(resolved, same(provider));
  });
}
