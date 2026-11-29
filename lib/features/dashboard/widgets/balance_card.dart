import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

class BalanceCard extends StatelessWidget {
  const BalanceCard({
    super.key,
    required this.totalBalance,
    required this.isBalanceVisible,
    required this.onToggleVisibility,
  });

  final int totalBalance;
  final bool isBalanceVisible;
  final VoidCallback onToggleVisibility;

  String get _formattedBalance {
    final formatter = NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    );

    return formatter.format(totalBalance);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: const Color(0xFF5145F5),
        borderRadius: BorderRadius.circular(22),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Card heading
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Total Saldo',
                style: TextStyle(
                  color: Color(0xFFE7E5FF),
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
              IconButton(
                onPressed: onToggleVisibility,
                tooltip: isBalanceVisible
                    ? 'Sembunyikan saldo'
                    : 'Tampilkan saldo',
                visualDensity: VisualDensity.compact,
                icon: Icon(
                  isBalanceVisible
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          // Total balance
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 200),
            child: Text(
              isBalanceVisible ? _formattedBalance : 'Rp ••••••••••',
              key: ValueKey(isBalanceVisible),
              style: const TextStyle(
                color: Colors.white,
                fontSize: 26,
                fontWeight: FontWeight.bold,
                letterSpacing: 0.2,
              ),
            ),
          ),

          const SizedBox(height: 8),

          // Balance description
          const Text(
            'Gabungan seluruh akun aktif',
            style: TextStyle(
              color: Color(0xFFDAD7FF),
              fontSize: 11,
              fontWeight: FontWeight.w400,
            ),
          ),
        ],
      ),
    );
  }
}
