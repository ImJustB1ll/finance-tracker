import 'package:material_ui/material_ui.dart';

import '../../../app/formatters.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../models/budget_data.dart';

/// Planning sub-tab — flat hairline budget rows with traffic-light progress.
class PlanningView extends StatelessWidget {
  const PlanningView({
    super.key,
    required this.month,
    required this.items,
    required this.isBalanceVisible,
    required this.onPreviousMonth,
    required this.onNextMonth,
    required this.onCopyLastMonth,
  });

  final DateTime month;
  final List<BudgetPlanItem> items;
  final bool isBalanceVisible;
  final VoidCallback onPreviousMonth;
  final VoidCallback onNextMonth;
  final VoidCallback onCopyLastMonth;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final totalPlanned = items.fold<double>(
      0,
      (sum, item) => sum + item.planned,
    );
    final totalSpent = items.fold<double>(0, (sum, item) => sum + item.spent);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _MonthNavigator(
          month: month,
          onPrevious: onPreviousMonth,
          onNext: onNextMonth,
        ),
        const SizedBox(height: 10),
        if (items.isEmpty)
          _EmptyPlan(onCopyLastMonth: onCopyLastMonth)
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
            fraction: totalPlanned > 0
                ? (totalSpent / totalPlanned).clamp(0.0, 1.0)
                : 0,
            color: _statusColor(
              totalPlanned > 0 ? totalSpent / totalPlanned : 0,
              palette,
            ),
            trackColor: palette.hairline,
          ),
          const SizedBox(height: 8),
          Align(
            alignment: Alignment.centerRight,
            child: TextButton(
              onPressed: onCopyLastMonth,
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
              child: const Text("Copy last month's plan"),
            ),
          ),
          const SizedBox(height: 4),
          for (var i = 0; i < items.length; i++) ...[
            _BudgetRow(
              item: items[i],
              isBalanceVisible: isBalanceVisible,
              palette: palette,
            ),
            if (i != items.length - 1)
              Container(height: 1, color: palette.hairline),
          ],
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
  const _EmptyPlan({required this.onCopyLastMonth});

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
            const SizedBox(height: 12),
            OutlinedButton(
              onPressed: onCopyLastMonth,
              style: OutlinedButton.styleFrom(
                foregroundColor: palette.ink,
                side: BorderSide(color: palette.border),
                minimumSize: const Size(44, 44),
                shape: const StadiumBorder(),
              ),
              child: const Text("Copy last month's plan"),
            ),
          ],
        ),
      ),
    );
  }
}

class _BudgetRow extends StatelessWidget {
  const _BudgetRow({
    required this.item,
    required this.isBalanceVisible,
    required this.palette,
  });

  final BudgetPlanItem item;
  final bool isBalanceVisible;
  final AppPalette palette;

  @override
  Widget build(BuildContext context) {
    final ratio = item.planned > 0 ? item.spent / item.planned : 0.0;
    final color = PlanningView._statusColor(ratio, palette);
    final percent = item.planned > 0
        ? '${(ratio * 100).round()}%'
        : (item.spent > 0 ? 'Over' : '—');

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  item.categoryName,
                  style: AppTypography.rowTitle.copyWith(color: palette.ink),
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
                  'Spent ${isBalanceVisible ? Money.formatWhole(item.spent) : '••••'}',
                  style: AppTypography.rowMeta.copyWith(
                    color: palette.inkMuted,
                    fontSize: 12,
                  ),
                ),
              ),
              Text(
                'Plan ${isBalanceVisible ? Money.formatWhole(item.planned) : '••••'}',
                style: AppTypography.rowMeta.copyWith(
                  color: palette.inkMuted,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ],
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
