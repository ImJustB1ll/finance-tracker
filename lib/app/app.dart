import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:finance_tracker/core/providers/finance_provider.dart';

import 'app_shell.dart';
import 'theme/app_theme.dart';

class FinanceTrackerApp extends StatelessWidget {
  const FinanceTrackerApp({super.key, this.financeProvider});

  /// Provider instance passed in from [main]. When null (tests), the app
  /// runs without a provider attached — existing screens don't consume it
  /// yet, so this is safe.
  final FinanceProvider? financeProvider;

  @override
  Widget build(BuildContext context) {
    final app = MaterialApp(
      title: 'Finance Tracker',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: ThemeMode.system,
      home: const AppShell(),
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
