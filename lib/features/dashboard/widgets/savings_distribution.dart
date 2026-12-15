import 'package:material_ui/material_ui.dart';

import '../../../app/formatters.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import 'ribbed_mesh_background.dart';

/// Warm sunset bento card — Savings Goals.
class SavingsDistribution extends StatelessWidget {
  const SavingsDistribution({
    super.key,
    required this.distribution,
    required this.isBalanceVisible,
    this.completedGoals = 2,
    this.totalGoals = 4,
    this.onTap,
  });

  final List<SavingsCategory> distribution;
  final bool isBalanceVisible;
  final int completedGoals;
  final int totalGoals;
  final VoidCallback? onTap;

  double get _totalSavings {
    return distribution.fold<double>(0, (total, c) => total + c.amount);
  }

  @override
  Widget build(BuildContext context) {
    final total = _totalSavings;

    return RibbedMeshBackground(
      gradient: AppColors.savingsWarmGradient,
      borderRadius: BorderRadius.circular(22),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onTap,
          splashColor: Colors.white.withValues(alpha: 0.18),
          highlightColor: Colors.white.withValues(alpha: 0.08),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Savings Goals',
                    style: AppTypography.cardTitle.copyWith(
                      color: Colors.white,
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Daily Savings',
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
                      isBalanceVisible ? Money.format(total) : '••••••••',
                      style: AppTypography.cardValue.copyWith(
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$completedGoals/$totalGoals goals',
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

class SavingsCategory {
  const SavingsCategory({
    required this.name,
    required this.amount,
    required this.color,
  });

  final String name;
  final double amount;
  final Color color;
}