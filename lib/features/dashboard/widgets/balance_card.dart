import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

class BalanceCard extends StatelessWidget {
  const BalanceCard({
    super.key,
    required this.totalBalance,
    required this.isBalanceVisible,
    required this.onToggleVisibility,
    this.onAccountDetailsTap,
  });

  final int totalBalance;
  final bool isBalanceVisible;
  final VoidCallback onToggleVisibility;
  final VoidCallback? onAccountDetailsTap;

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
          const Text(
            'Account Balance',
            style: TextStyle(
              color: Color(0xFFE1E1FF),
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),

          Row(
            children: [
              Expanded(
                child: AnimatedSwitcher(
                  duration: const Duration(milliseconds: 220),
                  layoutBuilder: (currentChild, previousChildren) {
                    return Stack(
                      alignment: Alignment.centerLeft,
                      children: [
                        ...previousChildren,
                        if (currentChild != null) currentChild,
                      ],
                    );
                  },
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
              ),

              IconButton(
                onPressed: onToggleVisibility,
                tooltip: isBalanceVisible ? 'Hide balance' : 'Show balance',
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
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
            ],
          ),
        ],
      ),
    );
  }
}
