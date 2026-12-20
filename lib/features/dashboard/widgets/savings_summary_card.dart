import 'package:material_ui/material_ui.dart';

import '../../../app/formatters.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import 'ribbed_mesh_background.dart';

/// Warm sunset bento card — combined savings total across all accounts.
class SavingsSummaryCard extends StatelessWidget {
  const SavingsSummaryCard({
    super.key,
    required this.totalSaved,
    required this.accountCount,
    required this.targetsMet,
    required this.targetsSet,
    required this.isBalanceVisible,
    this.onTap,
  });

  final double totalSaved;
  final int accountCount;
  final int targetsMet;
  final int targetsSet;
  final bool isBalanceVisible;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final subtitle = accountCount == 0
        ? 'No accounts yet'
        : 'Across $accountCount accounts';
    final caption = targetsSet > 0
        ? '$targetsMet of $targetsSet targets met'
        : 'No targets set';

    return RibbedMeshBackground(
      gradient: AppColors.savingsWarmGradient,
      borderRadius: BorderRadius.circular(22),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          splashColor: Colors.white.withValues(alpha: 0.18),
          highlightColor: Colors.white.withValues(alpha: 0.08),
          borderRadius: BorderRadius.circular(22),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Savings',
                    style: AppTypography.cardTitle.copyWith(
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.80),
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const Spacer(),
                AnimatedSwitcher(
                  duration: const Duration(milliseconds: 180),
                  layoutBuilder: (currentChild, previousChildren) => Stack(
                    alignment: Alignment.centerLeft,
                    children: [
                      ...previousChildren,
                      ?currentChild,
                    ],
                  ),
                  child: FittedBox(
                    key: ValueKey(isBalanceVisible),
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      isBalanceVisible ? Money.format(totalSaved) : '••••••••',
                      style: AppTypography.cardValue.copyWith(
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  caption,
                  style: AppTypography.cardCaption.copyWith(
                    color: Colors.white.withValues(alpha: 0.80),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
