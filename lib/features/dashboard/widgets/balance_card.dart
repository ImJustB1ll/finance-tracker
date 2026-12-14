import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

class BalanceCard extends StatelessWidget {
  const BalanceCard({
    super.key,
    required this.totalBalance,
    required this.isBalanceVisible,
    required this.onToggleVisibility,
    this.onAccountDetailsTap,
    this.onViewHistoryTap,
  });

  final int totalBalance;
  final bool isBalanceVisible;
  final VoidCallback onToggleVisibility;
  final VoidCallback? onAccountDetailsTap;
  final VoidCallback? onViewHistoryTap;

  String get _formattedBalance {
    return NumberFormat.currency(
      locale: 'id_ID',
      symbol: 'Rp ',
      decimalDigits: 0,
    ).format(totalBalance);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(21, 19, 17, 16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF343FAE), Color(0xFF4A47C9), Color(0xFF6255D8)],
        ),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: const Color(0xFF8C8BFF), width: 1),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF3537A3).withValues(alpha: 0.24),
            blurRadius: 20,
            offset: const Offset(0, 9),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.account_balance_wallet_outlined,
                color: Color(0xFFD7D9FF),
                size: 23,
              ),

              const SizedBox(width: 11),

              const Expanded(
                child: Text(
                  'Account Balance',
                  style: TextStyle(
                    color: Color(0xFFE1E1FF),
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),

              IconButton(
                onPressed: onToggleVisibility,
                tooltip: isBalanceVisible ? 'Hide balance' : 'Show balance',
                visualDensity: VisualDensity.compact,
                icon: Icon(
                  isBalanceVisible
                      ? Icons.visibility_off_outlined
                      : Icons.visibility_outlined,
                  color: const Color(0xFFD7D9FF),
                  size: 22,
                ),
              ),
            ],
          ),

          const SizedBox(height: 13),

          AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: Text(
              isBalanceVisible ? _formattedBalance : 'Rp ••••••••••',
              key: ValueKey(isBalanceVisible),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 29,
                fontWeight: FontWeight.w800,
                letterSpacing: -0.7,
              ),
            ),
          ),

          const SizedBox(height: 10),

          Container(
            padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.13),
              borderRadius: BorderRadius.circular(30),
              border: Border.all(color: Colors.white.withValues(alpha: 0.18)),
            ),
            child: const Text(
              'IDR  •  Utama',
              style: TextStyle(color: Colors.white, fontSize: 11),
            ),
          ),

          const SizedBox(height: 19),

          Divider(color: Colors.white.withValues(alpha: 0.22), height: 1),

          const SizedBox(height: 12),

          Row(
            children: [
              Expanded(
                child: InkWell(
                  onTap: onAccountDetailsTap,
                  borderRadius: BorderRadius.circular(8),
                  child: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 5),
                    child: Row(
                      children: [
                        Icon(
                          Icons.credit_card_rounded,
                          color: Color(0xFFD7D9FF),
                          size: 21,
                        ),

                        SizedBox(width: 9),

                        Flexible(
                          child: Text(
                            'Account Details',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(color: Colors.white, fontSize: 13),
                          ),
                        ),

                        SizedBox(width: 3),

                        Icon(
                          Icons.chevron_right_rounded,
                          color: Color(0xFFD7D9FF),
                          size: 20,
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(width: 8),

              Material(
                color: Colors.white.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(24),
                child: InkWell(
                  onTap: onViewHistoryTap,
                  borderRadius: BorderRadius.circular(24),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 13,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.22),
                      ),
                    ),
                    child: const Text(
                      'View History',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
