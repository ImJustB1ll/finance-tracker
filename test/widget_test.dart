import 'package:finance_tracker/app/app.dart';
import 'package:finance_tracker/app/formatters.dart';
import 'package:finance_tracker/core/providers/finance_provider.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';

/// All widget tests bypass StartupGate and mount AppShell directly with
/// a fresh (unbootstrapped) FinanceProvider. This avoids needing to
/// configure real google_sign_in / secure_storage / Sheets calls.
Widget _wrap({bool withProvider = true}) {
  final provider = FinanceProvider();
  return FinanceTrackerApp(
    financeProvider: withProvider ? provider : null,
    bypassOnboarding: true,
  );
}

void main() {
  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    await initializeDateFormatting('id_ID', null);
    await initializeDateFormatting('en_US', null);
  });

  setUp(() {
    appCurrency.value = AppCurrency.idr;
  });

  testWidgets('App launches on Home tab with dashboard content', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap());
    await tester.pumpAndSettle();

    expect(find.textContaining('Hello,'), findsWidgets);
    expect(find.text('Total Balance'), findsOneWidget);
    expect(find.text('Home'), findsWidgets);
    expect(find.text('Analytics'), findsWidgets);
    expect(find.text('Savings'), findsWidgets);
    expect(find.text('Debts'), findsWidgets);
    expect(find.text('Settings'), findsWidgets);
  });

  testWidgets('All five tabs navigate without throwing', (tester) async {
    await tester.pumpWidget(_wrap());
    await tester.pumpAndSettle();

    for (final tab in const [
      'Analytics',
      'Savings',
      'Debts',
      'Settings',
      'Home',
    ]) {
      await tester.tap(find.text(tab).first);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull, reason: 'Tab $tab threw');
    }
  });

  testWidgets('Currency toggle in Settings updates displayed amounts', (
    tester,
  ) async {
    await tester.pumpWidget(_wrap());
    await tester.pumpAndSettle();

    expect(find.textContaining('Rp '), findsWidgets);

    await tester.tap(find.text('Settings').first);
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('USD'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('USD'));
    await tester.pumpAndSettle();

    // Let the SnackBar dismiss so it can't overlay the nav bar.
    await tester.pump(const Duration(seconds: 3));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Home').first);
    await tester.pumpAndSettle();
    expect(find.textContaining(r'$'), findsWidgets);
  });
}
