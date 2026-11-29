import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

class DebtSummary extends StatelessWidget {
  const DebtSummary({
    super.key,
    required this.totalDebt,
    required this.totalReceivables,
    required this.activeDebtCount,
    required this.activeReceivableCount,
    required this.isBalanceVisible,
  });

  final int totalDebt;
  final int totalReceivables;

  final int activeDebtCount;
  final int activeReceivableCount;

  final bool isBalanceVisible;

  String _formatCurrency(int amount) {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(amount);
  }

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _buildDebtCard(
            title: 'Utang',
            amount: totalDebt,
            recordCount: activeDebtCount,
            icon: Icons.arrow_downward_rounded,
            color: const Color(0xFFDC5656),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildDebtCard(
            title: 'Piutang',
            amount: totalReceivables,
            recordCount: activeReceivableCount,
            icon: Icons.arrow_upward_rounded,
            color: const Color(0xFF16A36A),
          ),
        ),
      ],
    );
  }

  Widget _buildDebtCard({
    required String title,
    required int amount,
    required int recordCount,
    required IconData icon,
    required Color color,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: const Color(0xFFE9EAF0)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Color(0xFF202534),
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              Icon(icon, color: color, size: 19),
            ],
          ),
          const SizedBox(height: 12),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: Text(
              isBalanceVisible ? _formatCurrency(amount) : '••••••',
              key: ValueKey(isBalanceVisible),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: color,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          const SizedBox(height: 7),
          Text(
            '$recordCount belum lunas',
            style: const TextStyle(color: Color(0xFF777E8B), fontSize: 10),
          ),
        ],
      ),
    );
  }
}
