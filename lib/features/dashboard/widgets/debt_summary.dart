import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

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

  final int totalDebt;
  final int totalReceivables;
  final int activeDebtCount;
  final int activeReceivableCount;
  final bool isBalanceVisible;
  final DateTime nextDebtDueDate;
  final VoidCallback? onViewDetailsTap;

  String _formatCurrency(int amount) {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(amount);
  }

  String _formatDate(DateTime date) {
    return DateFormat('dd MMMM yyyy', 'id_ID').format(date);
  }

  String _dueStatus(DateTime dueDate) {
    final today = DateTime.now();

    final due = DateTime(dueDate.year, dueDate.month, dueDate.day);

    final current = DateTime(today.year, today.month, today.day);

    final daysRemaining = due.difference(current).inDays;

    if (daysRemaining < 0) {
      return 'Overdue • ${_formatDate(dueDate)}';
    }

    if (daysRemaining == 0) {
      return 'Due today • ${_formatDate(dueDate)}';
    }

    return 'Due in $daysRemaining days • ${_formatDate(dueDate)}';
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _DebtLoanCard(
          title: 'Debts',
          amount: totalDebt,
          activeCount: activeDebtCount,
          isBalanceVisible: isBalanceVisible,
          accentColor: const Color(0xFFE84D55),
          statusText: _dueStatus(nextDebtDueDate),
          detailLabel: 'Payment Due',
          detailValue: _formatDate(nextDebtDueDate),
          detailIcon: Icons.calendar_month_rounded,
          leadingIcon: Icons.north_east_rounded,
          onViewDetailsTap: onViewDetailsTap,
          formatCurrency: _formatCurrency,
        ),

        const SizedBox(height: 14),

        _DebtLoanCard(
          title: 'Loans',
          amount: totalReceivables,
          activeCount: activeReceivableCount,
          isBalanceVisible: isBalanceVisible,
          accentColor: const Color(0xFF514BCB),
          statusText: 'Active • Ongoing',
          detailLabel: 'Active Records',
          detailValue: '$activeReceivableCount ongoing records',
          detailIcon: Icons.handshake_rounded,
          leadingIcon: Icons.south_west_rounded,
          onViewDetailsTap: onViewDetailsTap,
          formatCurrency: _formatCurrency,
        ),
      ],
    );
  }
}

class _DebtLoanCard extends StatelessWidget {
  const _DebtLoanCard({
    required this.title,
    required this.amount,
    required this.activeCount,
    required this.isBalanceVisible,
    required this.accentColor,
    required this.statusText,
    required this.detailLabel,
    required this.detailValue,
    required this.detailIcon,
    required this.leadingIcon,
    required this.onViewDetailsTap,
    required this.formatCurrency,
  });

  final String title;
  final int amount;
  final int activeCount;
  final bool isBalanceVisible;
  final Color accentColor;
  final String statusText;
  final String detailLabel;
  final String detailValue;
  final IconData detailIcon;
  final IconData leadingIcon;
  final VoidCallback? onViewDetailsTap;
  final String Function(int amount) formatCurrency;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFE0E3EC)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF1B2340).withValues(alpha: 0.08),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          // Colored card header.
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 11),
            color: accentColor,
            child: Row(
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),

                const SizedBox(width: 12),

                Expanded(
                  child: Text(
                    statusText,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.end,
                    style: const TextStyle(
                      color: Color(0xFFF7F6FF),
                      fontSize: 11,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Card information.
          Padding(
            padding: const EdgeInsets.fromLTRB(15, 15, 15, 15),
            child: Row(
              children: [
                Expanded(
                  flex: 5,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Amount',
                        style: TextStyle(
                          color: Color(0xFF6E7687),
                          fontSize: 12,
                        ),
                      ),

                      const SizedBox(height: 3),

                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 180),
                        child: Text(
                          isBalanceVisible ? formatCurrency(amount) : '••••••',
                          key: ValueKey(isBalanceVisible),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFF111318),
                            fontSize: 21,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),

                      const SizedBox(height: 13),

                      Text(
                        detailLabel,
                        style: const TextStyle(
                          color: Color(0xFF6E7687),
                          fontSize: 12,
                        ),
                      ),

                      const SizedBox(height: 4),

                      Row(
                        children: [
                          Icon(
                            detailIcon,
                            color: const Color(0xFF7B8497),
                            size: 17,
                          ),

                          const SizedBox(width: 5),

                          Expanded(
                            child: Text(
                              detailValue,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: Color(0xFF191B21),
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(width: 13),

                Container(
                  width: 1,
                  height: 112,
                  color: const Color(0xFFE1E4EC),
                ),

                const SizedBox(width: 13),

                Expanded(
                  flex: 4,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Container(
                        width: 46,
                        height: 46,
                        decoration: BoxDecoration(
                          color: accentColor.withValues(alpha: 0.10),
                          shape: BoxShape.circle,
                        ),
                        child: Icon(leadingIcon, color: accentColor, size: 23),
                      ),

                      const SizedBox(height: 7),

                      Text(
                        '$activeCount active records',
                        maxLines: 2,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Color(0xFF636B7B),
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),

                      const SizedBox(height: 10),

                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed: onViewDetailsTap,
                          style: OutlinedButton.styleFrom(
                            foregroundColor: const Color(0xFF242936),
                            backgroundColor: const Color(0xFFF4F5F8),
                            side: const BorderSide(color: Color(0xFFD5D9E3)),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 5,
                              vertical: 8,
                            ),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            textStyle: const TextStyle(
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          child: const Text('View Details'),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
