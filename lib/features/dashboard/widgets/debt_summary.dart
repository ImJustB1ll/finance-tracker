import 'package:material_ui/material_ui.dart';

import '../../../app/formatters.dart';
import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import 'ribbed_mesh_background.dart';

/// Deep matte charcoal-slate bento — Debts & Upcoming.
class DebtSummary extends StatelessWidget {
  const DebtSummary({
    super.key,
    required this.totalDebt,
    required this.totalReceivables,
    required this.activeDebtCount,
    required this.activeReceivableCount,
    required this.isBalanceVisible,
    required this.nextDebtDueDate,
    this.onViewDetailsTap,
  });

  final double totalDebt;
  final double totalReceivables;
  final int activeDebtCount;
  final int activeReceivableCount;
  final bool isBalanceVisible;
  final DateTime? nextDebtDueDate;
  final VoidCallback? onViewDetailsTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isOverdue =
        nextDebtDueDate != null && nextDebtDueDate!.isBefore(DateTime.now());
    final dueText = nextDebtDueDate == null
        ? 'No upcoming due dates'
        : 'Next due ${Dates.short(nextDebtDueDate!)}';

    return RibbedMeshBackground(
      gradient: AppColors.darkSlateCardGradient,
      borderRadius: BorderRadius.circular(22),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: onViewDetailsTap,
          borderRadius: BorderRadius.circular(22),
          splashColor: Colors.white.withValues(alpha: 0.10),
          highlightColor: Colors.white.withValues(alpha: 0.06),
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    'Debts & Upcoming',
                    style: AppTypography.cardTitle.copyWith(
                      color: Colors.white,
                    ),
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
                      isBalanceVisible ? Money.format(totalDebt) : '••••••••',
                      style: AppTypography.cardValue.copyWith(
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  dueText,
                  style: AppTypography.cardCaption.copyWith(
                    color: isOverdue
                        ? palette.expense
                        : Colors.white.withValues(alpha: 0.80),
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
