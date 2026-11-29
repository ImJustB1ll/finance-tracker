import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

class CashFlowSummary extends StatelessWidget {
  const CashFlowSummary({
    super.key,
    required this.monthlyIncome,
    required this.monthlyExpenses,
    required this.isBalanceVisible,
  });

  final int monthlyIncome;
  final int monthlyExpenses;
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
          child: _buildCashFlowItem(
            title: 'Pemasukan bulan ini',
            amount: monthlyIncome,
            icon: Icons.trending_up_rounded,
            iconColor: const Color(0xFFA7F3D0),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: _buildCashFlowItem(
            title: 'Pengeluaran bulan ini',
            amount: monthlyExpenses,
            icon: Icons.trending_down_rounded,
            iconColor: const Color(0xFFFFD0D0),
          ),
        ),
      ],
    );
  }

  Widget _buildCashFlowItem({
    required String title,
    required int amount,
    required IconData icon,
    required Color iconColor,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(icon, color: iconColor, size: 17),
            const SizedBox(width: 5),
            Expanded(
              child: Text(
                title,
                style: const TextStyle(
                  color: Color(0xFFE4E2FF),
                  fontSize: 10,
                  fontWeight: FontWeight.w400,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: Text(
            isBalanceVisible ? _formatCurrency(amount) : '••••••••',
            key: ValueKey(isBalanceVisible),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 13,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    );
  }
}
