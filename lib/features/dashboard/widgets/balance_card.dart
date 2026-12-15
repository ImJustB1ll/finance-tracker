import 'package:material_ui/material_ui.dart';

import '../../../app/formatters.dart';
import '../../../app/theme/app_theme.dart';

/// Unboxed hero balance — rendered directly on the clean canvas.
class BalanceCard extends StatelessWidget {
  const BalanceCard({
    super.key,
    required this.totalBalance,
    required this.isBalanceVisible,
    required this.onToggleVisibility,
    this.onAccountDetailsTap,
    this.monthlyChangePercent = 3.4,
  });

  final double totalBalance;
  final bool isBalanceVisible;
  final VoidCallback onToggleVisibility;
  final VoidCallback? onAccountDetailsTap;
  final double monthlyChangePercent;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final deltaPositive = monthlyChangePercent >= 0;
    final deltaColor = deltaPositive ? palette.income : palette.expense;
    final deltaText =
        '${deltaPositive ? '+' : ''}${monthlyChangePercent.toStringAsFixed(1)}% this month';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Total Balance',
                style: AppTypography.heroLabel.copyWith(
                  color: palette.inkMuted,
                ),
              ),
            ),
            IconButton(
              onPressed: onToggleVisibility,
              tooltip: isBalanceVisible ? 'Hide balance' : 'Show balance',
              style: IconButton.styleFrom(
                minimumSize: const Size(44, 44),
                padding: EdgeInsets.zero,
                tapTargetSize: MaterialTapTargetSize.shrinkWrap,
              ),
              icon: Icon(
                isBalanceVisible
                    ? Icons.visibility_off_outlined
                    : Icons.visibility_outlined,
                color: palette.inkMuted,
                size: 20,
              ),
            ),
          ],
        ),
        const SizedBox(height: 2),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 180),
          switchInCurve: Curves.easeOutCubic,
          switchOutCurve: Curves.easeIn,
          layoutBuilder: (currentChild, previousChildren) => Stack(
            alignment: Alignment.centerLeft,
            children: [
              ...previousChildren,
              ?currentChild,
            ],
          ),
          child: SizedBox(
            key: ValueKey(isBalanceVisible),
            width: double.infinity,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Text(
                isBalanceVisible ? Money.format(totalBalance) : '••••••••',
                maxLines: 1,
                style: AppTypography.heroBalance.copyWith(color: palette.ink),
              ),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Text(
              deltaText,
              style: AppTypography.delta.copyWith(color: deltaColor),
            ),
            const Spacer(),
            if (onAccountDetailsTap != null)
              TextButton(
                onPressed: onAccountDetailsTap,
                style: TextButton.styleFrom(
                  foregroundColor: palette.inkMuted,
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  minimumSize: const Size(44, 32),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  textStyle: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text('Details'),
                    SizedBox(width: 2),
                    Icon(Icons.chevron_right_rounded, size: 16),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}
