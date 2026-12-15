import 'package:material_ui/material_ui.dart';

import '../../../app/formatters.dart';
import '../../../app/theme/app_theme.dart';

/// Flat hairline transaction list rendered directly on the canvas.
/// No card wrappers, no icon boxes — typography and alignment only.
class RecentTransactions extends StatelessWidget {
  const RecentTransactions({
    super.key,
    required this.transactions,
    required this.isBalanceVisible,
    this.onSeeAllTap,
  });

  final List<RecentTransactionItem> transactions;
  final bool isBalanceVisible;
  final VoidCallback? onSeeAllTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final latest = [...transactions]..sort((a, b) => b.date.compareTo(a.date));
    final visible = latest.take(5).toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Recent Transactions',
                style: AppTypography.sectionTitle.copyWith(color: palette.ink),
              ),
            ),
            if (onSeeAllTap != null)
              TextButton(
                onPressed: onSeeAllTap,
                style: TextButton.styleFrom(
                  foregroundColor: palette.inkMuted,
                  padding: EdgeInsets.zero,
                  minimumSize: const Size(44, 32),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  textStyle: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                child: const Text('See All'),
              ),
          ],
        ),
        const SizedBox(height: 6),
        if (visible.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Center(
              child: Text(
                'No transactions yet',
                style: TextStyle(color: palette.inkMuted, fontSize: 14),
              ),
            ),
          )
        else
          for (var i = 0; i < visible.length; i++) ...[
            _TransactionRow(
              transaction: visible[i],
              isBalanceVisible: isBalanceVisible,
            ),
            if (i != visible.length - 1)
              Container(height: 1, color: palette.hairline),
          ],
      ],
    );
  }
}

class _TransactionRow extends StatelessWidget {
  const _TransactionRow({
    required this.transaction,
    required this.isBalanceVisible,
  });

  final RecentTransactionItem transaction;
  final bool isBalanceVisible;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isIncome = transaction.type == 'income';
    final isTransfer = transaction.type == 'transfer';

    final amountColor = isIncome ? palette.income : palette.ink;
    final prefix = isIncome ? '+' : (isTransfer ? '' : '-');
    final amountText = isBalanceVisible
        ? '$prefix${Money.format(transaction.amount.abs())}'
        : '••••••';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  transaction.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.rowTitle.copyWith(color: palette.ink),
                ),
                const SizedBox(height: 3),
                Text(
                  transaction.category,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.rowMeta.copyWith(
                    color: palette.inkMuted,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Text(
            amountText,
            style: AppTypography.rowAmount.copyWith(color: amountColor),
          ),
        ],
      ),
    );
  }
}

class RecentTransactionItem {
  const RecentTransactionItem({
    required this.title,
    required this.category,
    required this.date,
    required this.amount,
    required this.type,
  });

  final String title;
  final String category;
  final DateTime date;
  final double amount;

  /// Supported values: income, expense, transfer.
  final String type;
}