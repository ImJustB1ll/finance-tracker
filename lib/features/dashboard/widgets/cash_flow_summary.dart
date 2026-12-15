import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import '../../../app/formatters.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import 'ribbed_mesh_background.dart';

/// Primary full-width bento card — Monthly Cash Flow.
class CashFlowSummary extends StatelessWidget {
  const CashFlowSummary({
    super.key,
    required this.monthlySpent,
    required this.monthlyBudget,
    required this.isBalanceVisible,
    this.onQuickActionTap,
  });

  final double monthlySpent;
  final double monthlyBudget;
  final bool isBalanceVisible;
  final VoidCallback? onQuickActionTap;

  double get _progress {
    if (monthlyBudget <= 0) return 0;
    return (monthlySpent / monthlyBudget).clamp(0.0, 1.0);
  }

  @override
  Widget build(BuildContext context) {
    final percent = (_progress * 100).round();
    final valueText = isBalanceVisible
        ? '${Money.formatWhole(monthlySpent)} / ${Money.formatWhole(monthlyBudget)}'
        : '•••• / ••••';

    return RibbedMeshBackground(
      gradient: AppColors.cashFlowAuroraGradient,
      borderRadius: BorderRadius.circular(24),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Monthly Cash Flow',
              style: AppTypography.cardTitle.copyWith(color: Colors.white),
            ),
            const SizedBox(height: 22),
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
                valueText,
                key: ValueKey(isBalanceVisible),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: AppTypography.cardValue.copyWith(color: Colors.white),
              ),
            ),
            const SizedBox(height: 14),
            _ProgressBar(fraction: _progress),
            const SizedBox(height: 8),
            Text(
              '$percent% of monthly budget',
              style: AppTypography.cardCaption.copyWith(
                color: Colors.white.withValues(alpha: 0.80),
              ),
            ),
            const SizedBox(height: 14),
            _FrostedCircleAction(
              icon: Icons.add_rounded,
              tooltip: 'Add transaction',
              onTap: onQuickActionTap,
            ),
          ],
        ),
      ),
    );
  }
}

class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.fraction});

  final double fraction;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 4,
      width: double.infinity,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.24),
        borderRadius: BorderRadius.circular(2),
      ),
      child: Align(
        alignment: Alignment.centerLeft,
        child: FractionallySizedBox(
          widthFactor: fraction,
          child: Container(
            height: 4,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
        ),
      ),
    );
  }
}

/// Translucent frosted circular quick action anchored bottom-left.
/// 44pt tap target, 38pt visual, blur confined to this small circle.
class _FrostedCircleAction extends StatelessWidget {
  const _FrostedCircleAction({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  final IconData icon;
  final String tooltip;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return Tooltip(
      message: tooltip,
      child: SizedBox(
        width: 44,
        height: 44,
        child: Material(
          color: Colors.transparent,
          shape: const CircleBorder(),
          child: InkWell(
            onTap: onTap,
            customBorder: const CircleBorder(),
            child: Center(
              child: SizedBox(
                width: 38,
                height: 38,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    ClipOval(
                      child: BackdropFilter(
                        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
                        child: ColoredBox(
                          color: Colors.white.withValues(alpha: 0.22),
                        ),
                      ),
                    ),
                    DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white.withValues(alpha: 0.40),
                          width: 1,
                        ),
                      ),
                      child: Center(
                        child: Icon(icon, color: Colors.white, size: 22),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}