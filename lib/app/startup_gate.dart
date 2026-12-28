import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../core/providers/finance_provider.dart';
import '../core/services/auth_service.dart';
import '../features/setup/screens/setup_screen.dart';
import 'app_shell.dart';
import 'theme/app_theme.dart';

/// Root router for the app's onboarding flow.
///
/// Decides on launch between:
///   - **Loading** — auth init + local bootstrap in flight
///   - **Error** — auth init failed (env missing, client misconfig, …)
///   - **SetupScreen** — signed out, or signed in without a connected sheet
///   - **AppShell** — signed in + spreadsheet ID stored
///
/// Reactive: when [FinanceProvider] notifies after [disconnect] or
/// [onConnected], the gate re-evaluates and swaps children.
class StartupGate extends StatefulWidget {
  const StartupGate({super.key});

  @override
  State<StartupGate> createState() => _StartupGateState();
}

class _StartupGateState extends State<StartupGate> {
  bool _initialized = false;
  String? _error;
  bool _initialSyncTriggered = false;

  @override
  void initState() {
    super.initState();
    _bootstrap();
  }

  Future<void> _bootstrap() async {
    try {
      await AuthService.instance.initialize();
      await AuthService.instance.trySilentSignIn();

      if (!mounted) return;
      final provider = context.read<FinanceProvider>();
      await provider.bootstrap();
    } on AuthException catch (e) {
      _error = e.message;
    } catch (e) {
      _error = e.toString();
    }

    if (!mounted) return;
    setState(() => _initialized = true);
  }

  void _retry() {
    setState(() {
      _error = null;
      _initialized = false;
      _initialSyncTriggered = false;
    });
    _bootstrap();
  }

  @override
  Widget build(BuildContext context) {
    if (!_initialized) return const _StartupLoadingScreen();

    if (_error != null) {
      return _StartupErrorScreen(message: _error!, onRetry: _retry);
    }

    final provider = context.watch<FinanceProvider>();
    if (!provider.isBootstrapped) return const _StartupLoadingScreen();

    final signedIn = AuthService.instance.isSignedIn;

    if (!signedIn || !provider.isConnected) {
      return const SetupScreen();
    }

    // Trigger the initial sync once after we land on AppShell — covers the
    // "app restarted with existing connection" path. Fresh sign-in goes
    // through FinanceProvider.onConnected which already syncs.
    if (!_initialSyncTriggered) {
      _initialSyncTriggered = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(provider.syncNow());
      });
    }

    return const AppShell();
  }
}

// ── Loading screen ──────────────────────────────────────────────

class _StartupLoadingScreen extends StatelessWidget {
  const _StartupLoadingScreen();

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Scaffold(
      backgroundColor: palette.canvas,
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              'Finance Tracker',
              style: TextStyle(
                color: palette.ink,
                fontSize: 22,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.4,
              ),
            ),
            const SizedBox(height: 20),
            SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: palette.inkMuted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ── Error screen ────────────────────────────────────────────────

class _StartupErrorScreen extends StatelessWidget {
  const _StartupErrorScreen({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Scaffold(
      backgroundColor: palette.canvas,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 32),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  'Cannot start',
                  style: TextStyle(
                    color: palette.ink,
                    fontSize: 20,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.3,
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  message,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: palette.inkMuted,
                    fontSize: 14,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  height: 44,
                  child: FilledButton(
                    onPressed: onRetry,
                    style: FilledButton.styleFrom(
                      backgroundColor: palette.ctaBackground,
                      foregroundColor: palette.ctaForeground,
                      elevation: 0,
                      shape: const StadiumBorder(),
                      padding: const EdgeInsets.symmetric(horizontal: 28),
                      textStyle: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    child: const Text('Retry'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
