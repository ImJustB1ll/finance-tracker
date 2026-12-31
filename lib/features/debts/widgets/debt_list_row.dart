import 'package:material_ui/material_ui.dart';

import '../../../app/formatters.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/models/debt_record.dart';
import '../models/debt_item.dart';

/// Flat hairline-compatible debt/receivable row.
/// No icon boxes, no nested cards — typography + thin progress bar only.
class DebtListRow extends StatelessWidget {
  const DebtListRow({
    super.key,
    required this.debt,
    required this.isBalanceVisible,
    required this.onTap,
  });

  final DebtRecord debt;
  final bool isBalanceVisible;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    final statusColor = debt.isPaid
        ? palette.income
        : debt.isOverdue
        ? palette.expense
        : debt.isDueSoon
        ? palette.warning
        : palette.inkMuted;

    final amountColor = debt.isPaid ? palette.inkSubtle : palette.ink;
    final amountText = isBalanceVisible
        ? Money.format(debt.isPaid ? debt.nominalAwal : debt.sisaNominal)
        : '••••••';

    final meta = debt.catatan.trim().isEmpty
        ? debt.typeLabel
        : '${debt.typeLabel} • ${debt.catatan.trim()}';

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        splashColor: palette.ink.withValues(alpha: 0.04),
        highlightColor: palette.ink.withValues(alpha: 0.03),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          debt.pihak,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.rowTitle.copyWith(
                            color: palette.ink,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          meta,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.rowMeta.copyWith(
                            color: palette.inkMuted,
                            fontSize: 12.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        amountText,
                        maxLines: 1,
                        style: AppTypography.rowAmount.copyWith(
                          color: amountColor,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        debt.dueLabel,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.end,
                        style: TextStyle(
                          color: statusColor,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              if (debt.isPartiallyPaid) ...[
                const SizedBox(height: 10),
                _ThinProgress(
                  fraction: debt.progress,
                  trackColor: palette.hairline,
                  fillColor: palette.ink.withValues(alpha: 0.55),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _ThinProgress extends StatelessWidget {
  const _ThinProgress({
    required this.fraction,
    required this.trackColor,
    required this.fillColor,
  });

  final double fraction;
  final Color trackColor;
  final Color fillColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 3,
      width: double.infinity,
      decoration: BoxDecoration(
        color: trackColor,
        borderRadius: BorderRadius.circular(2),
      ),
      child: Align(
        alignment: Alignment.centerLeft,
        child: FractionallySizedBox(
          widthFactor: fraction.clamp(0.0, 1.0),
          child: Container(
            height: 3,
            decoration: BoxDecoration(
              color: fillColor,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
      ),
    );
  }
}
