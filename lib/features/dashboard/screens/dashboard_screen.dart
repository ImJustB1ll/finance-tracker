import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme.dart';
import '../widgets/add_transaction_sheet.dart';
import '../widgets/balance_card.dart';
import '../widgets/bottom_navigation.dart';
import '../widgets/cash_flow_summary.dart';
import '../widgets/dashboard_header.dart';
import '../widgets/debt_summary.dart';
import '../widgets/recent_transactions.dart';
import '../widgets/savings_distribution.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  bool _isBalanceVisible = true;
  int _currentIndex = 0;

  // ── Mock data ────────────────────────────────────────────────
  final double _totalBalance = 24850.42;
  final double _monthlySpent = 4120;
  final double _monthlyBudget = 5000;
  final int _totalDebt = 1200;
  final int _totalReceivables = 350;
  final int _activeDebtCount = 1;
  final int _activeReceivableCount = 1;
  final DateTime _nextDebtDueDate = DateTime.now().add(const Duration(days: 3));

  final List<SavingsCategory> _savingsDistribution = const [
    SavingsCategory(
      name: 'Emergency Fund',
      amount: 4200.00,
      color: Color(0xFFE8506E),
    ),
    SavingsCategory(
      name: 'Investments',
      amount: 2400.00,
      color: Color(0xFFFFB84D),
    ),
    SavingsCategory(name: 'Travel', amount: 1200.00, color: Color(0xFFFF8A5B)),
    SavingsCategory(name: 'New Car', amount: 700.00, color: Color(0xFFF2545B)),
  ];

  final List<RecentTransactionItem> _recentTransactions = [
    RecentTransactionItem(
      title: 'Salary',
      category: 'Income',
      date: DateTime.now(),
      amount: 5000.00,
      type: 'income',
    ),
    RecentTransactionItem(
      title: 'Whole Foods Market',
      category: 'Groceries',
      date: DateTime.now().subtract(const Duration(hours: 3)),
      amount: 84.20,
      type: 'expense',
    ),
    RecentTransactionItem(
      title: 'Transfer to Savings',
      category: 'Transfer',
      date: DateTime.now().subtract(const Duration(days: 1)),
      amount: 500.00,
      type: 'transfer',
    ),
    RecentTransactionItem(
      title: 'Rent Payment',
      category: 'Housing',
      date: DateTime.now().subtract(const Duration(days: 2)),
      amount: 2400.00,
      type: 'expense',
    ),
    RecentTransactionItem(
      title: 'Freelance Project',
      category: 'Income',
      date: DateTime.now().subtract(const Duration(days: 3)),
      amount: 750.00,
      type: 'income',
    ),
  ];

  // ── Behavior ─────────────────────────────────────────────────
  void _toggleBalanceVisibility() {
    setState(() => _isBalanceVisible = !_isBalanceVisible);
  }

  void _onNavigationSelected(int index) {
    const destinations = ['Home', 'Analytics', 'Savings', 'Debts', 'Settings'];

    setState(() => _currentIndex = index);

    if (index == 0) return;

    _showMessage('${destinations[index]} screen is not available yet.');
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
      );
  }

  Future<void> _openAddTransaction() async {
    final item = await showAddTransactionSheet(context);
    if (!mounted || item == null) return;

    setState(() {
      _recentTransactions.insert(0, item);
    });
    _showMessage('Transaction added.');
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Scaffold(
      extendBody: true,
      backgroundColor: palette.canvas,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 132),
          children: [
            DashboardHeader(
              userName: 'Michael',
              onNotificationsTap: () {
                _showMessage('No new notifications.');
              },
            ),
            const SizedBox(height: 28),

            BalanceCard(
              totalBalance: _totalBalance,
              isBalanceVisible: _isBalanceVisible,
              onToggleVisibility: _toggleBalanceVisibility,
              onAccountDetailsTap: () {
                _showMessage('Account details are not available yet.');
              },
              monthlyChangePercent: 3.4,
            ),
            const SizedBox(height: 26),

            CashFlowSummary(
              monthlySpent: _monthlySpent,
              monthlyBudget: _monthlyBudget,
              isBalanceVisible: _isBalanceVisible,
              onQuickActionTap: _openAddTransaction,
            ),
            const SizedBox(height: 12),

            SizedBox(
              height: 164,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: SavingsDistribution(
                      distribution: _savingsDistribution,
                      isBalanceVisible: _isBalanceVisible,
                      completedGoals: 2,
                      totalGoals: 4,
                      onTap: () => _onNavigationSelected(2),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DebtSummary(
                      totalDebt: _totalDebt,
                      totalReceivables: _totalReceivables,
                      activeDebtCount: _activeDebtCount,
                      activeReceivableCount: _activeReceivableCount,
                      isBalanceVisible: _isBalanceVisible,
                      nextDebtDueDate: _nextDebtDueDate,
                      onViewDetailsTap: () => _onNavigationSelected(3),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            RecentTransactions(
              transactions: _recentTransactions,
              isBalanceVisible: _isBalanceVisible,
              onSeeAllTap: () => _onNavigationSelected(1),
            ),
          ],
        ),
      ),
      bottomNavigationBar: DashboardBottomNavigation(
        currentIndex: _currentIndex,
        onDestinationSelected: _onNavigationSelected,
      ),
    );
  }
}