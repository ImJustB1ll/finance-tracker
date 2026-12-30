import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/models/tx_record.dart';
import '../../../core/providers/finance_provider.dart';
import '../../../core/services/auth_service.dart';
import '../widgets/add_transaction_sheet.dart';
import '../widgets/balance_card.dart';
import '../widgets/cash_flow_summary.dart';
import '../widgets/dashboard_header.dart';
import '../widgets/debt_summary.dart';
import '../widgets/recent_transactions.dart';
import '../widgets/savings_summary_card.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({
    super.key,
    required this.isBalanceVisible,
    required this.onToggleBalanceVisibility,
    required this.onNavigate,
  });

  final bool isBalanceVisible;
  final VoidCallback onToggleBalanceVisibility;
  final ValueChanged<int> onNavigate;

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
      );
  }

    Future<void> _openAddTransaction() async {
    final provider = context.read<FinanceProvider>();
    final result = await showAddTransactionSheet(context);
    if (!mounted || result == null) return;

    if (result.goToSettings) {
      widget.onNavigate(4);
      return;
    }

    final record = result.record;
    if (record == null) return;

    await provider.saveTransaction(record);
    if (!mounted) return;
    _showMessage('Transaction saved.');
  }
  
  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final provider = context.watch<FinanceProvider>();
    final now = DateTime.now();
    final user = AuthService.instance.currentUser;

    final recent = provider.recentTransactions(limit: 5);
    final recentItems = recent
        .map((tx) => _mapRecentTransaction(provider, tx))
        .toList(growable: false);

    return ColoredBox(
      color: palette.canvas,
      child: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 132),
          children: [
            DashboardHeader(
              userName: user?.firstName ?? 'There',
              profileImageUrl: user?.photoUrl,
              onNotificationsTap: () {
                _showMessage('No new notifications.');
              },
            ),
            const SizedBox(height: 28),

            BalanceCard(
              totalBalance: provider.totalBalance,
              isBalanceVisible: widget.isBalanceVisible,
              onToggleVisibility: widget.onToggleBalanceVisibility,
              onAccountDetailsTap: () {
                _showMessage('Account details are not available yet.');
              },
            ),
            const SizedBox(height: 26),

            CashFlowSummary(
              monthlySpent: provider.monthlySpent(now.year, now.month),
              monthlyBudget: provider.monthlyBudget(now.year, now.month),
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
                      totalSaved: provider.totalSavings,
                      accountCount: provider.savingsAccountCount,
                      targetsMet: provider.savingsTargetsMet,
                      targetsSet: provider.savingsTargetsSet,
                      isBalanceVisible: widget.isBalanceVisible,
                      onTap: () => widget.onNavigate(2),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: DebtSummary(
                      totalDebt: provider.totalDebt,
                      totalReceivables: provider.totalReceivables,
                      activeDebtCount: provider.activeDebtCount,
                      activeReceivableCount: provider.activeReceivableCount,
                      isBalanceVisible: widget.isBalanceVisible,
                      nextDebtDueDate: provider.nextDebtDueDate,
                      onViewDetailsTap: () => widget.onNavigate(3),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 30),

            RecentTransactions(
              transactions: recentItems,
              isBalanceVisible: widget.isBalanceVisible,
              onSeeAllTap: () => widget.onNavigate(1),
            ),
          ],
        ),
      ),
    );
  }

  RecentTransactionItem _mapRecentTransaction(
    FinanceProvider provider,
    TransactionRecord tx,
  ) {
    String categoryName;
    if (tx.tipe == TxType.transfer) {
      categoryName = 'Transfer';
    } else if (tx.kategoriId == null) {
      categoryName = 'Uncategorized';
    } else {
      final match = provider.categories
          .where((c) => c.id == tx.kategoriId)
          .toList();
      categoryName = match.isEmpty ? 'Uncategorized' : match.first.nama;
    }

    return RecentTransactionItem(
      title: tx.catatan.isEmpty ? 'Transaction' : tx.catatan,
      category: categoryName,
      date: tx.tanggal,
      amount: tx.nominal,
      type: tx.tipe == TxType.pemasukan
          ? 'income'
          : tx.tipe == TxType.transfer
          ? 'transfer'
          : 'expense',
    );
  }
}
