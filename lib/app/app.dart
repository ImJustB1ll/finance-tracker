import 'package:finance_tracker/core/providers/finance_provider.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'startup_gate.dart';
import 'theme/app_theme.dart';
import 'app_shell.dart';

class FinanceTrackerApp extends StatelessWidget {
  const FinanceTrackerApp({
    super.key,
    this.financeProvider,
    this.bypassOnboarding = false,
  });

  /// Provider instance passed in from [main]. When null, the app runs
  /// without a provider attached — safe for tests that don't touch
  /// provider-driven widgets.
  final FinanceProvider? financeProvider;

  /// Test-only shortcut: skip [StartupGate] and mount [AppShell] directly.
  /// Production always uses `false`.
  final bool bypassOnboarding;

  @override
  Widget build(BuildContext context) {
    final app = MaterialApp(
      title: 'Finance Tracker',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      home: bypassOnboarding ? const AppShell() : const StartupGate(),
    );

    if (financeProvider == null) return app;

    return MultiProvider(
      providers: [
        ChangeNotifierProvider<FinanceProvider>.value(value: financeProvider!),
      ],
      child: app,
    );
  }
}
