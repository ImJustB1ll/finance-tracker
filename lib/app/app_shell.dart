import 'package:material_ui/material_ui.dart';

import '../features/analytics/screens/analytics_screen.dart';
import '../features/dashboard/screens/dashboard_screen.dart';
import '../features/dashboard/widgets/bottom_navigation.dart';
import '../features/debts/models/debt_item.dart';
import '../features/debts/screens/debts_screen.dart';
import '../features/savings/models/savings_account.dart';
import '../features/savings/screens/savings_screen.dart';
import '../features/settings/screens/settings_screen.dart';
import 'formatters.dart';
import 'theme/app_theme.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _currentIndex = 0;
  bool _isBalanceVisible = true;

  List<DebtItem> _debts = DebtMockData.initial();
  List<SavingsAccount> _savingsAccounts = SavingsMockData.initial();

  // ── Debt getters (unchanged from Step 4) ─────────────────────
  double get _totalDebt => _debts
      .where((d) => d.type == DebtType.hutang && !d.isPaid)
      .fold(0, (sum, d) => sum + d.remainingAmount);

  double get _totalReceivables => _debts
      .where((d) => d.type == DebtType.piutang && !d.isPaid)
      .fold(0, (sum, d) => sum + d.remainingAmount);

  int get _activeDebtCount =>
      _debts.where((d) => d.type == DebtType.hutang && !d.isPaid).length;

  int get _activeReceivableCount =>
      _debts.where((d) => d.type == DebtType.piutang && !d.isPaid).length;

  DateTime get _nextDebtDueDate {
    final active =
        _debts
            .where(
              (d) =>
                  d.type == DebtType.hutang && !d.isPaid && d.dueDate != null,
            )
            .toList()
          ..sort((a, b) => a.dueDate!.compareTo(b.dueDate!));
    return active.isNotEmpty
        ? active.first.dueDate!
        : DateTime.now().add(const Duration(days: 3));
  }

  // ── Savings getters ──────────────────────────────────────────
  double get _totalSavings =>
      _savingsAccounts.fold<double>(0, (sum, account) => sum + account.balance);

  int get _savingsAccountCount => _savingsAccounts.length;

  int get _savingsTargetsSet =>
      _savingsAccounts.where((account) => account.hasTarget).length;

  int get _savingsTargetsMet => _savingsAccounts
      .where((account) => account.hasTarget && account.isTargetReached)
      .length;

  void _onNavigate(int index) {
    if (index == _currentIndex) return;
    setState(() => _currentIndex = index);
  }

  void _toggleBalanceVisibility() {
    setState(() => _isBalanceVisible = !_isBalanceVisible);
  }

  void _onDebtsChanged(List<DebtItem> updated) {
    setState(() => _debts = updated);
  }

  void _onSavingsChanged(List<SavingsAccount> updated) {
    setState(() => _savingsAccounts = updated);
  }

  @override
  Widget build(BuildContext context) {
    // Rebuilds the whole tab tree when `appCurrency` changes so every
    // Money.format() call re-evaluates with the new currency.
    return ValueListenableBuilder<AppCurrency>(
      valueListenable: appCurrency,
      builder: (context, currency, _) {
        final palette = context.palette;
        return Scaffold(
          extendBody: true,
          backgroundColor: palette.canvas,
          body: IndexedStack(
            index: _currentIndex,
            children: [
              DashboardScreen(
                isBalanceVisible: _isBalanceVisible,
                onToggleBalanceVisibility: _toggleBalanceVisibility,
                onNavigate: _onNavigate,
                totalDebt: _totalDebt,
                totalReceivables: _totalReceivables,
                activeDebtCount: _activeDebtCount,
                activeReceivableCount: _activeReceivableCount,
                nextDebtDueDate: _nextDebtDueDate,
                savingsTotal: _totalSavings,
                savingsAccountCount: _savingsAccountCount,
                savingsTargetsMet: _savingsTargetsMet,
                savingsTargetsSet: _savingsTargetsSet,
              ),
              AnalyticsScreen(isBalanceVisible: _isBalanceVisible),
              SavingsScreen(
                accounts: _savingsAccounts,
                onAccountsChanged: _onSavingsChanged,
                isBalanceVisible: _isBalanceVisible,
              ),
              DebtsScreen(
                debts: _debts,
                onDebtsChanged: _onDebtsChanged,
                isBalanceVisible: _isBalanceVisible,
              ),
              SettingsScreen(isBalanceVisible: _isBalanceVisible),
            ],
          ),
          bottomNavigationBar: DashboardBottomNavigation(
            currentIndex: _currentIndex,
            onDestinationSelected: _onNavigate,
          ),
        );
      },
    );
  }
}
