import 'package:material_ui/material_ui.dart';

import '../features/analytics/screens/analytics_screen.dart';
import '../features/dashboard/screens/dashboard_screen.dart';
import '../features/dashboard/widgets/bottom_navigation.dart';
import 'theme/app_theme.dart';

/// Owns the tab index and the shared balance-visibility flag.
/// Liquid Glass nav lives here (control layer only).
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _currentIndex = 0;
  bool _isBalanceVisible = true;

  void _onNavigate(int index) {
    if (index == _currentIndex) return;
    setState(() => _currentIndex = index);
  }

  void _toggleBalanceVisibility() {
    setState(() => _isBalanceVisible = !_isBalanceVisible);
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
          ),
          AnalyticsScreen(isBalanceVisible: _isBalanceVisible),
          const _PlaceholderTab(label: 'Savings'),
          const _PlaceholderTab(label: 'Debts & Loans'),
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
