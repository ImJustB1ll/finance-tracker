import 'package:finance_tracker/app/theme/app_colors.dart';
import 'package:fl_chart/fl_chart.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/formatters.dart';
import '../../../app/theme/app_theme.dart';
import '../models/analytics_data.dart';

/// Donut + ranked legend. Data comes from [AnalyticsAggregator].
/// Palette is deliberately muted and avoids green/red so it never
/// collides with income/expense semantics.
class SpendingBreakdownCard extends StatelessWidget {
  const SpendingBreakdownCard({
    super.key,
    required this.isBalanceVisible,
    required this.slices,
    required this.caption,
  });

  final bool isBalanceVisible;
  final List<CategorySlice> slices;
  final String caption;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final total = slices.fold<double>(0, (sum, s) => sum + s.amount);

    return Container(
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: palette.hairline),
      ),
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Spending Breakdown',
                  style: AppTypography.sectionTitle.copyWith(
                    color: palette.ink,
                    fontSize: 16,
                  ),
                ),
              ),
              Text(
                caption,
                style: AppTypography.rowMeta.copyWith(
                  color: palette.inkMuted,
                  fontSize: 12,
                ),
              ),
            ],
          ),
          if (slices.isEmpty) ...[
            const SizedBox(height: 24),
            Center(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 20),
                child: Text(
                  'No spending in this period',
                  style: TextStyle(color: palette.inkMuted, fontSize: 13),
                ),
              ),
            ),
          ] else ...[
            const SizedBox(height: 16),
            SizedBox(
              height: 190,
              child: Stack(
                alignment: Alignment.center,
                children: [
                  PieChart(
                    PieChartData(
                      sectionsSpace: 2,
                      centerSpaceRadius: 62,
                      startDegreeOffset: -90,
                      sections: [
                        for (final slice in slices)
                          PieChartSectionData(
                            value: slice.amount,
                            color: slice.color,
                            radius: 22,
                            showTitle: false,
                          ),
                      ],
                    ),
                  ),
                  Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        'Total spent',
                        style: TextStyle(
                          color: palette.inkMuted,
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        isBalanceVisible ? Money.formatWhole(total) : '••••',
                        style: AppTypography.cardValue.copyWith(
                          color: palette.ink,
                          fontSize: 22,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            for (final slice in slices)
              _LegendRow(
                slice: slice,
                percentage: total > 0 ? slice.amount / total * 100 : 0,
                isBalanceVisible: isBalanceVisible,
                palette: palette,
              ),
          ],
        ],
      ),
    );
  }
}

class _LegendRow extends StatelessWidget {
  const _LegendRow({
    required this.slice,
    required this.percentage,
    required this.isBalanceVisible,
    required this.palette,
  });

  final CategorySlice slice;
  final double percentage;
  final bool isBalanceVisible;
  final AppPalette palette;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Row(
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: slice.color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              slice.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: palette.ink,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          SizedBox(
            width: 48,
            child: Text(
              '${percentage.toStringAsFixed(0)}%',
              textAlign: TextAlign.right,
              style: TextStyle(
                color: palette.inkMuted,
                fontSize: 12,
                fontWeight: FontWeight.w500,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            isBalanceVisible ? Money.formatWhole(slice.amount) : '••••',
            textAlign: TextAlign.right,
            style: TextStyle(
              color: palette.ink,
              fontSize: 14,
              fontWeight: FontWeight.w600,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ],
      ),
    );
  }
}
