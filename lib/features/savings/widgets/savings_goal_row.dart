import 'package:material_ui/material_ui.dart';

import '../../../app/formatters.dart';
import '../../../app/theme/app_theme.dart';
import '../models/savings_goal.dart';

/// Flat hairline-compatible savings goal row.
/// No icon boxes, no nested cards — typography + thin progress bar only.
class SavingsGoalRow extends StatelessWidget {
  const SavingsGoalRow({
    super.key,
    required this.goal,
    required this.isBalanceVisible,
    required this.onTap,
  });

  final SavingsGoal goal;
  final bool isBalanceVisible;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    final statusColor = goal.isCompleted
        ? palette.income
        : goal.isOverdueTarget
        ? palette.expense
        : palette.inkMuted;

    final currentText =
        isBalanceVisible ? Money.format(goal.currentAmount) : '••••••';
    final targetText =
        isBalanceVisible ? 'of ${Money.format(goal.targetAmount)}' : 'of ••••';
    final remainingText = goal.isCompleted
        ? 'Goal reached'
        : isBalanceVisible
        ? '${Money.format(goal.remainingAmount)} to go'
        : '•••• to go';
    final percentText = '${(goal.progress * 100).round()}%';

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
                          goal.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: AppTypography.rowTitle.copyWith(
                            color: palette.ink,
                          ),
                        ),
                        const SizedBox(height: 3),
                        Text(
                          goal.statusLabel,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: statusColor,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                            fontFeatures: const [FontFeature.tabularFigures()],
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
                        currentText,
                        maxLines: 1,
                        style: AppTypography.rowAmount.copyWith(
                          color: goal.isCompleted
                              ? palette.inkMuted
                              : palette.ink,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        targetText,
                        maxLines: 1,
                        style: AppTypography.rowMeta.copyWith(
                          color: palette.inkMuted,
                          fontSize: 11.5,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 10),
              _ThinProgress(
                fraction: goal.progress,
                trackColor: palette.hairline,
                fillColor: goal.color,
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      remainingText,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.rowMeta.copyWith(
                        color: palette.inkMuted,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  Text(
                    percentText,
                    style: TextStyle(
                      color: palette.inkMuted,
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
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
      height: 4,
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
            height: 4,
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