import 'package:material_ui/material_ui.dart';

import '../features/analytics/screens/analytics_screen.dart';
import '../features/dashboard/screens/dashboard_screen.dart';
import '../features/dashboard/widgets/bottom_navigation.dart';
import '../features/dashboard/widgets/savings_distribution.dart';
import '../features/debts/models/debt_item.dart';
import '../features/debts/screens/debts_screen.dart';
import '../features/savings/models/savings_goal.dart';
import '../features/savings/screens/savings_screen.dart';
import 'theme/app_theme.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _currentIndex = 0;
  bool _isBalanceVisible = true;

  List<DebtItem> _debts = DebtMockData.initial();
  List<SavingsGoal> _savingsGoals = SavingsMockData.initial();

  double get _totalDebt => _debts
      .where((d) => d.type == DebtType.hutang && !d.isPaid)
      .fold(0, (sum, d) => sum + d.remainingAmount);

  double get _totalReceivables => _debts
      .where((d) => d.type == DebtType.piutang && !d.isPaid)
      .fold(0, (sum, d) => sum + d.remainingAmount);

  int get _activeDebtCount =>
      _debts.where((d) => d.type == DebtType.hutang && !d.isPaid).length;

  int get _activeReceivableCount =>
      _debts.where((d) => d.type == DebtType.piutang && !d.isPaid).length;

  DateTime get _nextDebtDueDate {
    final active = _debts
        .where(
          (d) => d.type == DebtType.hutang && !d.isPaid && d.dueDate != null,
        )
        .toList()
      ..sort((a, b) => a.dueDate!.compareTo(b.dueDate!));
    return active.isNotEmpty
        ? active.first.dueDate!
        : DateTime.now().add(const Duration(days: 3));
  }

  List<SavingsCategory> get _savingsDistribution => [
        for (final goal in _savingsGoals)
          SavingsCategory(
            name: goal.name,
            amount: goal.currentAmount,
            color: goal.color,
          ),
      ];

  int get _completedSavingsGoals =>
      _savingsGoals.where((goal) => goal.isCompleted).length;

  int get _totalSavingsGoals => _savingsGoals.length;

  void _onNavigate(int index) {
    if (index == _currentIndex) return;
    setState(() => _currentIndex = index);
  }

  void _toggleBalanceVisibility() {
    setState(() => _isBalanceVisible = !_isBalanceVisible);
  }

  void _onDebtsChanged(List<DebtItem> updated) {
    setState(() => _debts = updated);
  }

  void _onSavingsChanged(List<SavingsGoal> updated) {
    setState(() => _savingsGoals = updated);
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Scaffold(
      extendBody: true,
      backgroundColor: palette.canvas,
      body: IndexedStack(
        index: _currentIndex,
        children: [
          DashboardScreen(
            isBalanceVisible: _isBalanceVisible,
            onToggleBalanceVisibility: _toggleBalanceVisibility,
            onNavigate: _onNavigate,
            totalDebt: _totalDebt,
            totalReceivables: _totalReceivables,
            activeDebtCount: _activeDebtCount,
            activeReceivableCount: _activeReceivableCount,
            nextDebtDueDate: _nextDebtDueDate,
            savingsDistribution: _savingsDistribution,
            completedSavingsGoals: _completedSavingsGoals,
            totalSavingsGoals: _totalSavingsGoals,
          ),
          AnalyticsScreen(isBalanceVisible: _isBalanceVisible),
          SavingsScreen(
            savingsGoals: _savingsGoals,
            onSavingsChanged: _onSavingsChanged,
            isBalanceVisible: _isBalanceVisible,
          ),
          DebtsScreen(
            debts: _debts,
            onDebtsChanged: _onDebtsChanged,
            isBalanceVisible: _isBalanceVisible,
          ),
          const _PlaceholderTab(label: 'Settings'),
        ],
      ),
      bottomNavigationBar: DashboardBottomNavigation(
        currentIndex: _currentIndex,
        onDestinationSelected: _onNavigate,
      ),
    );
  }
}

class _PlaceholderTab extends StatelessWidget {
  const _PlaceholderTab({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return ColoredBox(
      color: palette.canvas,
      child: SafeArea(
        bottom: false,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: TextStyle(
                  color: palette.ink,
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                'Coming soon',
                style: TextStyle(color: palette.inkMuted, fontSize: 14),
              ),
            ],
          ),
        ),
      ),
    );
  }
}