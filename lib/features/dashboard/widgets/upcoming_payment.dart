import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

class UpcomingPayment extends StatelessWidget {
  const UpcomingPayment({
    super.key,
    required this.partyName,
    required this.amount,
    required this.dueDate,
    required this.isOverdue,
    required this.isReceivable,
  });

  final String partyName;
  final double amount;
  final DateTime dueDate;
  final bool isOverdue;
  final bool isReceivable;

  String get _formattedAmount {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(amount);
  }

  String get _formattedDate {
    return DateFormat('dd MMMM yyyy', 'id_ID').format(dueDate);
  }

  @override
  Widget build(BuildContext context) {
    final Color statusColor = isOverdue
        ? Colors.red
        : isReceivable
        ? Colors.green
        : Colors.orange;

    final String statusLabel = isOverdue
        ? 'Terlambat'
        : isReceivable
        ? 'Piutang'
        : 'Segera jatuh tempo';

    final IconData paymentIcon = isReceivable
        ? Icons.call_received_rounded
        : Icons.payment_rounded;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: statusColor.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(paymentIcon, color: statusColor, size: 23),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  statusLabel,
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  partyName,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  _formattedDate,
                  style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Text(
            _formattedAmount,
            textAlign: TextAlign.end,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
