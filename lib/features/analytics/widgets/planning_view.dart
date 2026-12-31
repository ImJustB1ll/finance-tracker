import 'package:finance_tracker/app/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/formatters.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/providers/finance_provider.dart';

/// Planning sub-tab — flat hairline budget rows with traffic-light
/// progress. Reads [BudgetProgress] from [FinanceProvider] via the
/// parent screen.
class PlanningView extends StatelessWidget {
  const PlanningView({
    super.key,
    required this.month,
    required this.items,
    required this.isBalanceVisible,
    required this.onPreviousMonth,
    required this.onNextMonth,
    required this.onCopyLastMonth,
    required this.onAddBudget,
    required this.onTapItem,
    required this.canAddBudget,
    required this.canCopyLastMonth,
  });

  final DateTime month;
  final List<BudgetProgress> items;
  final bool isBalanceVisible;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;
  final VoidCallback onCopyLastMonth;
  final VoidCallback onAddBudget;
  final ValueChanged<BudgetProgress> onTapItem;
  final bool canAddBudget;
  final bool canCopyLastMonth;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    final totalPlanned = items.fold<double>(
      0,
      (sum, p) => sum + p.budget.nominalRencana,
    );
    final totalSpent = items.fold<double>(0, (sum, p) => sum + p.spent);
    final totalRatio = totalPlanned > 0 ? totalSpent / totalPlanned : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _MonthNavigator(
          month: month,
          onPrevious: onPreviousMonth,
          onNext: onNextMonth,
        ),
        const SizedBox(height: 12),

        if (items.isEmpty)
          _EmptyPlan(
            canAddBudget: canAddBudget,
            canCopyLastMonth: canCopyLastMonth,
            onAddBudget: onAddBudget,
            onCopyLastMonth: onCopyLastMonth,
          )
        else ...[
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Planned',
                      style: AppTypography.rowMeta.copyWith(
                        color: palette.inkMuted,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isBalanceVisible
                          ? Money.formatWhole(totalPlanned)
                          : '••••',
                      style: AppTypography.cardValue.copyWith(
                        color: palette.ink,
                        fontSize: 20,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Spent',
                      style: AppTypography.rowMeta.copyWith(
                        color: palette.inkMuted,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      isBalanceVisible ? Money.formatWhole(totalSpent) : '••••',
                      style: AppTypography.cardValue.copyWith(
                        color: palette.ink,
                        fontSize: 20,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          _ProgressBar(
            fraction: totalRatio.clamp(0.0, 1.0),
            color: _statusColor(totalRatio, palette),
            trackColor: palette.hairline,
          ),
          const SizedBox(height: 20),

          for (var i = 0; i < items.length; i++) ...[
            _BudgetRow(
              progress: items[i],
              isBalanceVisible: isBalanceVisible,
              palette: palette,
              onTap: () => onTapItem(items[i]),
            ),
            if (i != items.length - 1)
              Container(height: 1, color: palette.hairline),
          ],

          const SizedBox(height: 8),
          if (canAddBudget)
            Center(
              child: TextButton(
                onPressed: onAddBudget,
                style: TextButton.styleFrom(
                  foregroundColor: palette.ink,
                  minimumSize: const Size(44, 44),
                  textStyle: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.add_rounded, size: 16),
                    SizedBox(width: 4),
                    Text('Add another budget'),
                  ],
                ),
              ),
            ),
          if (canCopyLastMonth)
            Center(
              child: TextButton(
                onPressed: onCopyLastMonth,
                style: TextButton.styleFrom(
                  foregroundColor: palette.inkMuted,
                  minimumSize: const Size(44, 44),
                  textStyle: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                child: const Text("Copy last month's plan"),
              ),
            ),
        ],
      ],
    );
  }

  static Color _statusColor(double ratio, AppPalette palette) {
    if (ratio >= 1.0) return palette.expense;
    if (ratio >= 0.8) return palette.warning;
    return palette.income;
  }
}

// ── Sub-widgets ──────────────────────────────────────────────────

class _MonthNavigator extends StatelessWidget {
  const _MonthNavigator({
    required this.month,
    required this.onPrevious,
    required this.onNext,
  });

  final DateTime month;
  final VoidCallback onPrevious;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Row(
      children: [
        IconButton(
          onPressed: onPrevious,
          tooltip: 'Previous month',
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
          icon: Icon(Icons.chevron_left_rounded, color: palette.ink),
        ),
        Expanded(
          child: Text(
            Dates.monthYear(month),
            textAlign: TextAlign.center,
            style: AppTypography.rowTitle.copyWith(color: palette.ink),
          ),
        ),
        IconButton(
          onPressed: onNext,
          tooltip: 'Next month',
          padding: EdgeInsets.zero,
          constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
          icon: Icon(Icons.chevron_right_rounded, color: palette.ink),
        ),
      ],
    );
  }
}

class _EmptyPlan extends StatelessWidget {
  const _EmptyPlan({
    required this.canAddBudget,
    required this.canCopyLastMonth,
    required this.onAddBudget,
    required this.onCopyLastMonth,
  });

  final bool canAddBudget;
  final bool canCopyLastMonth;
  final VoidCallback onAddBudget;
  final VoidCallback onCopyLastMonth;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 28),
      child: Center(
        child: Column(
          children: [
            Text(
              'No budget plan for this month',
              style: TextStyle(color: palette.inkMuted, fontSize: 14),
            ),
            const SizedBox(height: 16),
            if (canAddBudget)
              SizedBox(
                height: 44,
                child: FilledButton(
                  onPressed: onAddBudget,
                  style: FilledButton.styleFrom(
                    backgroundColor: palette.ctaBackground,
                    foregroundColor: palette.ctaForeground,
                    elevation: 0,
                    shape: const StadiumBorder(),
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    textStyle: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  child: const Text('Add Budget'),
                ),
              ),
            if (canCopyLastMonth) ...[
              const SizedBox(height: 8),
              OutlinedButton(
                onPressed: onCopyLastMonth,
                style: OutlinedButton.styleFrom(
                  foregroundColor: palette.ink,
                  side: BorderSide(color: palette.border),
                  minimumSize: const Size(44, 44),
                  shape: const StadiumBorder(),
                  textStyle: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                child: const Text("Copy last month's plan"),
              ),
            ],
            if (!canAddBudget && !canCopyLastMonth) ...[
              const SizedBox(height: 8),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Text(
                  'Add expense categories in Settings, then come back '
                  'to set a budget.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: palette.inkMuted,
                    fontSize: 12.5,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _BudgetRow extends StatelessWidget {
  const _BudgetRow({
    required this.progress,
    required this.isBalanceVisible,
    required this.palette,
    required this.onTap,
  });

  final BudgetProgress progress;
  final bool isBalanceVisible;
  final AppPalette palette;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ratio = progress.ratio;
    final color = PlanningView._statusColor(ratio, palette);
    final percent = progress.budget.nominalRencana > 0
        ? '${(ratio * 100).round()}%'
        : '—';
    final isOver = progress.spent > progress.budget.nominalRencana;
    final overBy = (progress.spent - progress.budget.nominalRencana).clamp(
      0.0,
      double.infinity,
    );
    final catName = progress.category?.nama ?? 'Uncategorized';
    final catColor = progress.category?.color ?? palette.inkMuted;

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
                children: [
                  Container(
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: catColor,
                      shape: BoxShape.circle,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      catName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: AppTypography.rowTitle.copyWith(
                        color: palette.ink,
                      ),
                    ),
                  ),
                  Text(
                    percent,
                    style: TextStyle(
                      color: color,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              _ProgressBar(
                fraction: ratio.clamp(0.0, 1.0),
                color: color,
                trackColor: palette.hairline,
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Spent ${isBalanceVisible ? Money.formatWhole(progress.spent) : '••••'}',
                      style: AppTypography.rowMeta.copyWith(
                        color: palette.inkMuted,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  Text(
                    isBalanceVisible
                        ? (isOver
                              ? 'Over by ${Money.formatWhole(overBy)}'
                              : 'Plan ${Money.formatWhole(progress.budget.nominalRencana)}')
                        : 'Plan ••••',
                    style: AppTypography.rowMeta.copyWith(
                      color: isOver ? palette.expense : palette.inkMuted,
                      fontSize: 12,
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

class _ProgressBar extends StatelessWidget {
  const _ProgressBar({
    required this.fraction,
    required this.color,
    required this.trackColor,
  });

  final double fraction;
  final Color color;
  final Color trackColor;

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
              color: color,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
      ),
    );
  }
}
