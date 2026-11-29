import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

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
    return DateFormat('dd MMM yyyy', 'id_ID').format(date);
  }

  @override
  Widget build(BuildContext context) {
    final latestTransactions = [...transactions]
      ..sort((a, b) => b.date.compareTo(a.date));

    final displayedTransactions = latestTransactions.take(5).toList();

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Transaksi Terakhir',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ),
              if (onSeeAllTap != null)
                TextButton(
                  onPressed: onSeeAllTap,
                  child: const Text('Lihat Semua'),
                ),
            ],
          ),
          const SizedBox(height: 8),
          if (displayedTransactions.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(
                child: Text(
                  'Belum ada transaksi',
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            )
          else
            ...displayedTransactions.map((transaction) {
              final isIncome = transaction.type == 'income';
              final isTransfer = transaction.type == 'transfer';

              final Color amountColor = isIncome
                  ? Colors.green
                  : isTransfer
                  ? Colors.blue
                  : Colors.red;

              final IconData icon = isIncome
                  ? Icons.arrow_downward_rounded
                  : isTransfer
                  ? Icons.swap_horiz_rounded
                  : Icons.arrow_upward_rounded;

              final String prefix = isIncome
                  ? '+'
                  : isTransfer
                  ? ''
                  : '-';

              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: amountColor.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Icon(icon, color: amountColor, size: 20),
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
                              fontSize: 14,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${transaction.category} • ${_formatDate(transaction.date)}',
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey.shade600,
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
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: amountColor,
                      ),
                    ),
                  ],
                ),
              );
            }),
        ],
      ),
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
