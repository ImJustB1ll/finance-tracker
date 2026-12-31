import 'package:material_ui/material_ui.dart';

import '../../../app/formatters.dart';
import '../../../app/theme/app_theme.dart';

/// Flat hairline-compatible upcoming payment row.
class UpcomingPayment extends StatelessWidget {
  const UpcomingPayment({
    super.key,
    required this.partyName,
    required this.amount,
    required this.dueDate,
    required this.isOverdue,
    required this.isReceivable,
    required this.isBalanceVisible,
  });

  final String partyName;
  final double amount;
  final DateTime dueDate;
  final bool isOverdue;
  final bool isReceivable;
  final bool isBalanceVisible;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final dateLabel = Dates.short(dueDate);

    final statusLabel = isOverdue
        ? 'Overdue'
        : isReceivable
        ? 'Receivable'
        : 'Upcoming';

    final statusColor = isOverdue
        ? palette.expense
        : isReceivable
        ? palette.income
        : palette.warning;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  partyName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.rowTitle.copyWith(color: palette.ink),
                ),
                const SizedBox(height: 3),
                Text(
                  '$statusLabel • $dateLabel',
                  style: AppTypography.rowMeta.copyWith(color: statusColor),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Text(
            isBalanceVisible ? Money.format(amount) : '••••••',
            style: AppTypography.rowAmount.copyWith(
              color: isOverdue ? palette.expense : palette.ink,
            ),
          ),
        ],
      ),
    );
  }
}
