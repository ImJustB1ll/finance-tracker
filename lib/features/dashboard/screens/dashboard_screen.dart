import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../widgets/balance_card.dart';
import '../widgets/bottom_navigation.dart';
import '../widgets/cash_flow_summary.dart';
import '../widgets/dashboard_header.dart';
import '../widgets/debt_summary.dart';
import '../widgets/recent_transactions.dart';
import '../widgets/savings_distribution.dart';
import '../widgets/upcoming_payment.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  bool _isBalanceVisible = true;
  int _currentIndex = 0;

  // Temporary mock data.
  // We will replace this with actual account data later.
  final int _totalBalance = 12500000;
  final int _monthlyIncome = 8500000;
  final int _monthlyExpenses = 3200000;

  final int _totalDebt = 4500000;
  final int _totalReceivables = 2000000;

  final List<SavingsCategory> _savingsDistribution = const [
    SavingsCategory(name: 'Tunai', amount: 1500000, color: Color(0xFF7357D9)),
    SavingsCategory(name: 'Bank', amount: 8500000, color: Color(0xFF42A5F5)),
    SavingsCategory(
      name: 'E-Wallet',
      amount: 2500000,
      color: Color(0xFFFFB74D),
    ),
  ];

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
    if (index == 0) {
      setState(() {
        _currentIndex = 0;
      });
      return;
    }

    const destinations = ['', 'Analitik', 'Utang & Piutang', 'Pengaturan'];

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('${destinations[index]} belum tersedia.'),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  void _showNotifications() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Belum ada notifikasi baru.'),
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now();

    return Scaffold(
      backgroundColor: AppColors.headerBackground,
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          slivers: [
             SliverToBoxAdapter(
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    DashboardHeader(
                      userName: 'Pengguna',
                      onNotificationsTap: _showNotifications,
                    ),

                    const SizedBox(height: 24),

                    BalanceCard(
                      totalBalance: _totalBalance,
                      isBalanceVisible: _isBalanceVisible,
                      onToggleVisibility: _toggleBalanceVisibility,
                    ),

                    const SizedBox(height: 16),

                    CashFlowSummary(
                      monthlyIncome: _monthlyIncome,
                      monthlyExpenses: _monthlyExpenses,
                      isBalanceVisible: _isBalanceVisible,
                    ),
                  ],
                ),
              ),
            ),
            SliverFillRemaining(
              hasScrollBody: false,
              child: Container(
                width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
                  decoration: const BoxDecoration(
                    color: AppColors.background,
                    borderRadius: BorderRadius.vertical(
                    top: Radius.circular(28),
                  ),
                ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Ringkasan Utang & Piutang',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 12),

                  DebtSummary(
                    totalDebt: _totalDebt,
                    totalReceivables: _totalReceivables,
                    activeDebtCount: 3,
                    activeReceivableCount: 2,
                    isBalanceVisible: _isBalanceVisible,
                  ),

                  const SizedBox(height: 24),

                  const Text(
                    'Jatuh Tempo Terdekat',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                  ),

                  const SizedBox(height: 12),

                  UpcomingPayment(
                    partyName: 'Pinjaman Laptop',
                    amount: 750000,
                    dueDate: today.add(const Duration(days: 3)),
                    isOverdue: false,
                    isReceivable: false,
                  ),

                  const SizedBox(height: 24),

                  SavingsDistribution(
                    distribution: _savingsDistribution,
                    isBalanceVisible: _isBalanceVisible,
                  ),

                  const SizedBox(height: 24),

                  RecentTransactions(
                    transactions: _recentTransactions,
                    isBalanceVisible: _isBalanceVisible,
                    onSeeAllTap: () {
                      _onNavigationSelected(1);
                    },
                  ),
                ]),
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
