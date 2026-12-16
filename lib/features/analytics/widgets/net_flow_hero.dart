import 'package:material_ui/material_ui.dart';

import '../../../app/formatters.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../../dashboard/widgets/ribbed_mesh_background.dart';
import '../models/analytics_data.dart';

/// Gradient-ribbed hero — the analytics screen's single expressive card.
/// All text stays pure white for contrast over the mesh artwork.
class NetFlowHero extends StatelessWidget {
  const NetFlowHero({
    super.key,
    required this.data,
    required this.isBalanceVisible,
  });

  final AnalyticsPeriodData data;
  final bool isBalanceVisible;

  @override
  Widget build(BuildContext context) {
    final positive = data.netFlow >= 0;
    final prefix = positive ? '+' : '-';
    final netText = isBalanceVisible
        ? '$prefix${Money.format(data.netFlow.abs())}'
        : '••••••••';
    final deltaSign = data.deltaPercent >= 0 ? '+' : '';
    final deltaText =
        '$deltaSign${data.deltaPercent.toStringAsFixed(1)}% vs last period';

    return RibbedMeshBackground(
      gradient: AppColors.analyticsHeroGradient,
      borderRadius: BorderRadius.circular(24),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Net Cash Flow',
              style: AppTypography.cardTitle.copyWith(color: Colors.white),
            ),
            const SizedBox(height: 18),
            AnimatedSwitcher(
              duration: const Duration(milliseconds: 180),
              layoutBuilder: (currentChild, previousChildren) => Stack(
                alignment: Alignment.centerLeft,
                children: [
                  ...previousChildren,
                  ?currentChild,
                ],
              ),
              child: Text(
                netText,
                key: ValueKey(isBalanceVisible),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.cardValue.copyWith(
                  color: Colors.white,
                  fontSize: 32,
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              deltaText,
              style: AppTypography.cardCaption.copyWith(
                color: Colors.white.withValues(alpha: 0.82),
              ),
            ),
            const SizedBox(height: 16),
            Container(height: 1, color: Colors.white.withValues(alpha: 0.18)),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: _SubMetric(
                    label: 'Income',
                    amount: data.income,
                    isBalanceVisible: isBalanceVisible,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: _SubMetric(
                    label: 'Expenses',
                    amount: data.expense,
                    isBalanceVisible: isBalanceVisible,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SubMetric extends StatelessWidget {
  const _SubMetric({
    required this.label,
    required this.amount,
    required this.isBalanceVisible,
  });

  final String label;
  final double amount;
  final bool isBalanceVisible;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            color: Colors.white.withValues(alpha: 0.78),
            fontSize: 12,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 3),
        Text(
          isBalanceVisible ? Money.format(amount) : '••••',
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 16,
            fontWeight: FontWeight.w600,
            fontFeatures: [FontFeature.tabularFigures()],
          ),
        ),
      ],
    );
  }
}
