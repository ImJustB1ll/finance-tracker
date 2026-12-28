import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme.dart';
import '../widgets/add_transaction_sheet.dart';
import '../widgets/balance_card.dart';
import '../widgets/cash_flow_summary.dart';
import '../widgets/dashboard_header.dart';
import '../widgets/debt_summary.dart';
import '../widgets/recent_transactions.dart';
import '../widgets/savings_summary_card.dart';
import '../../../core/services/auth_service.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    super.key,
    required this.isBalanceVisible,
    required this.onToggleBalanceVisibility,
    required this.onNavigate,
    this.totalDebt,
    this.totalReceivables,
    this.activeDebtCount,
    this.activeReceivableCount,
    this.nextDebtDueDate,
    this.savingsTotal,
    this.savingsAccountCount,
    this.savingsTargetsMet,
    this.savingsTargetsSet,
  });

  final bool isBalanceVisible;
  final VoidCallback onToggleBalanceVisibility;
  final ValueChanged<int> onNavigate;

  final double? totalDebt;
  final double? totalReceivables;
  final int? activeDebtCount;
  final int? activeReceivableCount;
  final DateTime? nextDebtDueDate;

  final double? savingsTotal;
  final int? savingsAccountCount;
  final int? savingsTargetsMet;
  final int? savingsTargetsSet;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  // ── Mock data ────────────────────────────────────────────────
  final double _totalBalance = 24850420;
  final double _monthlySpent = 4120000;
  final double _monthlyBudget = 5000000;
  final double _totalDebt = 1200000;
  final double _totalReceivables = 350000;
  final int _activeDebtCount = 1;
  final int _activeReceivableCount = 1;
  final DateTime _nextDebtDueDate = DateTime.now().add(const Duration(days: 3));

  final List<RecentTransactionItem> _recentTransactions = [
    RecentTransactionItem(
      title: 'Salary',
      category: 'Income',
      date: DateTime.now(),
      amount: 8500000,
      type: 'income',
    ),
    RecentTransactionItem(
      title: 'Groceries',
      category: 'Groceries',
      date: DateTime.now().subtract(const Duration(hours: 3)),
      amount: 620000,
      type: 'expense',
    ),
    RecentTransactionItem(
      title: 'Transfer to Savings',
      category: 'Transfer',
      date: DateTime.now().subtract(const Duration(days: 1)),
      amount: 500000,
      type: 'transfer',
    ),
    RecentTransactionItem(
      title: 'Rent Payment',
      category: 'Housing',
      date: DateTime.now().subtract(const Duration(days: 2)),
      amount: 2400000,
      type: 'expense',
    ),
    RecentTransactionItem(
      title: 'Freelance Project',
      category: 'Income',
      date: DateTime.now().subtract(const Duration(days: 3)),
      amount: 750000,
      type: 'income',
    ),
  ];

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

    setState(() => _recentTransactions.insert(0, item));
    _showMessage('Transaction added.');
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return ColoredBox(
      color: palette.canvas,
      child: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 132),
          children: [
            DashboardHeader(
              userName: AuthService.instance.currentUser?.firstName ?? 'There',
              profileImageUrl: AuthService.instance.currentUser?.photoUrl,
              onNotificationsTap: () {
                _showMessage('No new notifications.');
              },
            ),
            const SizedBox(height: 28),

            BalanceCard(
              totalBalance: _totalBalance,
              isBalanceVisible: widget.isBalanceVisible,
              onToggleVisibility: widget.onToggleBalanceVisibility,
              onAccountDetailsTap: () {
                _showMessage('Account details are not available yet.');
              },
              monthlyChangePercent: 3.4,
            ),
            const SizedBox(height: 26),

            CashFlowSummary(
              monthlySpent: _monthlySpent,
              monthlyBudget: _monthlyBudget,
              isBalanceVisible: widget.isBalanceVisible,
              onQuickActionTap: _openAddTransaction,
            ),
            const SizedBox(height: 12),

            SizedBox(
              height: 164,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: SavingsSummaryCard(
                      totalSaved: widget.savingsTotal ?? 8500000,
                      accountCount: widget.savingsAccountCount ?? 4,
                      targetsMet: widget.savingsTargetsMet ?? 1,
                      targetsSet: widget.savingsTargetsSet ?? 3,
                      isBalanceVisible: widget.isBalanceVisible,
                      onTap: () => widget.onNavigate(2),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DebtSummary(
                      totalDebt: widget.totalDebt ?? _totalDebt,
                      totalReceivables:
                          widget.totalReceivables ?? _totalReceivables,
                      activeDebtCount:
                          widget.activeDebtCount ?? _activeDebtCount,
                      activeReceivableCount:
                          widget.activeReceivableCount ??
                          _activeReceivableCount,
                      isBalanceVisible: widget.isBalanceVisible,
                      nextDebtDueDate:
                          widget.nextDebtDueDate ?? _nextDebtDueDate,
                      onViewDetailsTap: () => widget.onNavigate(3),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            RecentTransactions(
              transactions: _recentTransactions,
              isBalanceVisible: widget.isBalanceVisible,
              onSeeAllTap: () => widget.onNavigate(1),
            ),
          ],
        ),
      ),
    );
  }
}
