import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../widgets/balance_card.dart';
import '../widgets/bottom_navigation.dart';
import '../widgets/dashboard_header.dart';
import '../widgets/debt_summary.dart';
import '../widgets/recent_transactions.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  bool _isBalanceVisible = true;
  int _currentIndex = 0;

  // Temporary mock data.
  // Replace these values with actual account data later.
  final int _totalBalance = 12500000;
  final int _totalDebt = 4500000;
  final int _totalReceivables = 2000000;

  final int _activeDebtCount = 3;
  final int _activeReceivableCount = 2;

  final DateTime _nextDebtDueDate = DateTime.now().add(const Duration(days: 3));

  final List<RecentTransactionItem> _recentTransactions = [
    RecentTransactionItem(
      title: 'Gaji Bulanan',
      category: 'Pekerjaan',
      date: DateTime.now(),
      amount: 8500000,
      type: 'income',
    ),
    RecentTransactionItem(
      title: 'Belanja Bulanan',
      category: 'Kebutuhan',
      date: DateTime.now().subtract(const Duration(days: 1)),
      amount: 1200000,
      type: 'expense',
    ),
    RecentTransactionItem(
      title: 'Transfer ke Tabungan',
      category: 'Transfer',
      date: DateTime.now().subtract(const Duration(days: 2)),
      amount: 500000,
      type: 'transfer',
    ),
    RecentTransactionItem(
      title: 'Makan Siang',
      category: 'Makanan',
      date: DateTime.now().subtract(const Duration(days: 3)),
      amount: 45000,
      type: 'expense',
    ),
    RecentTransactionItem(
      title: 'Freelance Project',
      category: 'Pekerjaan',
      date: DateTime.now().subtract(const Duration(days: 4)),
      amount: 750000,
      type: 'income',
    ),
  ];

  void _toggleBalanceVisibility() {
    setState(() {
      _isBalanceVisible = !_isBalanceVisible;
    });
  }

  void _onNavigationSelected(int index) {
    const destinations = [
      'Home',
      'Analytics',
      'Savings',
      'Debts & Loans',
      'Settings',
    ];

    setState(() {
      _currentIndex = index;
    });

    if (index == 0) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('${destinations[index]} screen is not available yet.'),
          duration: const Duration(seconds: 2),
        ),
      );
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
      );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      extendBody: true,
      backgroundColor: AppColors.headerBackground,

      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
            // Dark header section.
            SliverToBoxAdapter(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(20, 15, 20, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DashboardHeader(
                      userName: 'Pengguna',
                      onSearchTap: () {
                        _showMessage('Search is not available yet.');
                      },
                      onNotificationsTap: () {
                        _showMessage('No new notifications.');
                      },
                    ),

                    const SizedBox(height: 24),

                    BalanceCard(
                      totalBalance: _totalBalance,
                      isBalanceVisible: _isBalanceVisible,
                      onToggleVisibility: _toggleBalanceVisibility,
                      onAccountDetailsTap: () {
                        _showMessage('Account details are not available yet.');
                      },
                      onViewHistoryTap: () {
                        _onNavigationSelected(1);
                      },
                    ),
                  ],
                ),
              ),
            ),

            // Main white content section.
            SliverToBoxAdapter(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(16, 22, 16, 132),
                decoration: const BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(27)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Expanded(
                          child: Text(
                            'Debts & Loans',
                            style: TextStyle(
                              color: Color(0xFF17191F),
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),

                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 11,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF0F1F5),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '${_activeDebtCount + _activeReceivableCount} active',
                            style: const TextStyle(
                              color: Color(0xFF555D6D),
                              fontSize: 11,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 15),

                    DebtSummary(
                      totalDebt: _totalDebt,
                      totalReceivables: _totalReceivables,
                      activeDebtCount: _activeDebtCount,
                      activeReceivableCount: _activeReceivableCount,
                      isBalanceVisible: _isBalanceVisible,
                      nextDebtDueDate: _nextDebtDueDate,
                      onViewDetailsTap: () {
                        _onNavigationSelected(3);
                      },
                    ),

                    const SizedBox(height: 27),

                    RecentTransactions(
                      transactions: _recentTransactions,
                      isBalanceVisible: _isBalanceVisible,
                      onSeeAllTap: () {
                        _onNavigationSelected(1);
                      },
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),

      bottomNavigationBar: DashboardBottomNavigation(
        currentIndex: _currentIndex,
        onDestinationSelected: _onNavigationSelected,
      ),
    );
  }
}
