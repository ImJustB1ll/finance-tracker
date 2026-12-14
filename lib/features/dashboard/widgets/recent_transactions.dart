import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

class RecentTransactions extends StatelessWidget {
  const RecentTransactions({
    super.key,
    required this.transactions,
    required this.isBalanceVisible,
    this.onSeeAllTap,
  });

  final List<RecentTransactionItem> transactions;
  final bool isBalanceVisible;
  final VoidCallback? onSeeAllTap;

  String _formatCurrency(double amount) {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(amount);
  }

  String _formatDate(DateTime date) {
    return DateFormat('EEEE, dd MMM yyyy', 'id_ID').format(date);
  }

  String _formatTime(DateTime date) {
    return DateFormat('HH:mm', 'id_ID').format(date);
  }

  @override
  Widget build(BuildContext context) {
    final latestTransactions = [...transactions]
      ..sort((a, b) => b.date.compareTo(a.date));

    final totalAmount = latestTransactions.fold<double>(
      0,
      (total, transaction) => total + transaction.amount.abs(),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Recent Transactions',
                style: TextStyle(
                  color: Color(0xFF17191F),
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),

            if (onSeeAllTap != null)
              TextButton(
                onPressed: onSeeAllTap,
                style: TextButton.styleFrom(
                  foregroundColor: const Color(0xFF514BCB),
                  padding: EdgeInsets.zero,
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text('See All'),
              ),
          ],
        ),

        const SizedBox(height: 7),

        Row(
          children: [
            Expanded(
              child: Text(
                _formatDate(DateTime.now()),
                style: const TextStyle(color: Color(0xFF747C8D), fontSize: 11),
              ),
            ),

            Text(
              'Total ${latestTransactions.length} transactions: '
              '${isBalanceVisible ? _formatCurrency(totalAmount) : '••••••'}',
              textAlign: TextAlign.end,
              style: const TextStyle(color: Color(0xFF747C8D), fontSize: 11),
            ),
          ],
        ),

        const SizedBox(height: 12),

        if (latestTransactions.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 24),
            child: Center(
              child: Text(
                'No transactions yet',
                style: TextStyle(color: Color(0xFF747C8D)),
              ),
            ),
          )
        else
          ...latestTransactions.take(5).map((transaction) {
            final isIncome = transaction.type == 'income';
            final isTransfer = transaction.type == 'transfer';

            final Color amountColor = isIncome
                ? const Color(0xFF15945B)
                : isTransfer
                ? const Color(0xFF326BC4)
                : const Color(0xFFE14D55);

            final IconData icon = isIncome
                ? Icons.south_west_rounded
                : isTransfer
                ? Icons.swap_horiz_rounded
                : Icons.north_east_rounded;

            final String prefix = isIncome
                ? '+'
                : isTransfer
                ? ''
                : '-';

            return Padding(
              padding: const EdgeInsets.symmetric(vertical: 9),
              child: Row(
                children: [
                  Container(
                    width: 43,
                    height: 43,
                    decoration: BoxDecoration(
                      color: amountColor.withValues(alpha: 0.09),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(icon, color: amountColor, size: 22),
                  ),

                  const SizedBox(width: 12),

                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          transaction.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFF17191F),
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                          ),
                        ),

                        const SizedBox(height: 4),

                        Text(
                          '${_formatTime(transaction.date)} • '
                          '${transaction.category}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            color: Color(0xFF747C8D),
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(width: 8),

                  Text(
                    isBalanceVisible
                        ? '$prefix${_formatCurrency(transaction.amount)}'
                        : '••••••',
                    textAlign: TextAlign.end,
                    style: TextStyle(
                      color: amountColor,
                      fontSize: 13,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            );
          }),
      ],
    );
  }
}

class RecentTransactionItem {
  const RecentTransactionItem({
    required this.title,
    required this.category,
    required this.date,
    required this.amount,
    required this.type,
  });

  final String title;
  final String category;
  final DateTime date;
  final double amount;

  /// Supported values: income, expense, transfer.
  final String type;
}
