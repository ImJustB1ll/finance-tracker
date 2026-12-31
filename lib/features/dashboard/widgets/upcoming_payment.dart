import 'package:material_ui/material_ui.dart';

import '../../../app/formatters.dart';
import '../../../app/theme/app_theme.dart';

/// Flat hairline-compatible upcoming payment row.
///
/// Consumes [dueLabel] from the DebtRecordUI extension so the Home row
/// and the Debts tab speak the same vocabulary.
class UpcomingPayment extends StatelessWidget {
  const UpcomingPayment({
    super.key,
    required this.partyName,
    required this.amount,
    required this.dueLabel,
    required this.isOverdue,
    required this.isDueSoon,
    required this.isBalanceVisible,
  });

  final String partyName;
  final double amount;
  final String dueLabel;
  final bool isOverdue;
  final bool isDueSoon;
  final bool isBalanceVisible;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    final statusColor = isOverdue
        ? palette.expense
        : isDueSoon
        ? palette.warning
        : palette.inkMuted;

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
                  dueLabel,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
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
