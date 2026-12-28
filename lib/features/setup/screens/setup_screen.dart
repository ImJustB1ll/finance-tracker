import 'package:finance_tracker/app/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/providers/finance_provider.dart';
import '../../../core/services/auth_service.dart';
import '../../../core/services/secure_config_service.dart';
import '../../../core/services/sheets_api_service.dart';

/// First-run / re-connect flow.
///
/// Two phases, driven by [AuthService.instance.isSignedIn]:
///   1. **Sign in** — user taps "Sign in with Google" → account picker +
///      `drive.file` consent.
///   2. **Connect** — create a fresh spreadsheet (default) or paste an
///      existing spreadsheet ID.
///
/// On success (spreadsheet ID stored + `provider.onConnected` called),
/// [StartupGate] rebuilds automatically and swaps in `AppShell` — this
/// screen does NOT navigate.
class SetupScreen extends StatefulWidget {
  const SetupScreen({super.key});

  @override
  State<SetupScreen> createState() => _SetupScreenState();
}

class _SetupScreenState extends State<SetupScreen> {
  bool _busy = false;
  String? _error;

  bool _showExistingSheetInput = false;
  final TextEditingController _sheetIdController = TextEditingController();

  bool get _signedIn => AuthService.instance.isSignedIn;

  @override
  void dispose() {
    _sheetIdController.dispose();
    super.dispose();
  }

  // ── Actions ─────────────────────────────────────────────────────

  Future<void> _signIn() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await AuthService.instance.signIn();
      if (!mounted) return;
      setState(() => _busy = false);
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = e.message;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = e.toString();
      });
    }
  }

  Future<void> _createSheet() async {
    if (_busy) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final id = await SheetsApiService.instance
          .createAndInitializeSpreadsheet();
      await SecureConfigService().setSpreadsheetId(id);
      if (!mounted) return;
      await context.read<FinanceProvider>().onConnected(id);
      // StartupGate rebuilds automatically.
    } on SheetsApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = e.message;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = e.toString();
      });
    }
  }

  Future<void> _connectExisting() async {
    if (_busy) return;
    final id = _sheetIdController.text.trim();
    if (id.isEmpty) return;

    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      // Validate: fetchAll must succeed — confirms the ID exists, the
      // account has access, and the 6 expected tabs are present.
      await SheetsApiService.instance.fetchAll(id);
      await SecureConfigService().setSpreadsheetId(id);
      if (!mounted) return;
      await context.read<FinanceProvider>().onConnected(id);
    } on SheetsApiException catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = 'Could not connect: ${e.message}';
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = e.toString();
      });
    }
  }

  // ── Build ───────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Scaffold(
      backgroundColor: palette.canvas,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(24, 40, 24, 40),
          children: [
            Text(
              'Finance Tracker',
              style: TextStyle(
                color: palette.ink,
                fontSize: 28,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.6,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              _signedIn
                  ? 'Connect a Google Sheet to store your data.'
                  : 'Sign in with Google to get started.',
              style: TextStyle(
                color: palette.inkMuted,
                fontSize: 14,
                height: 1.4,
              ),
            ),
            const SizedBox(height: 40),

            if (!_signedIn)
              _buildSignInStep(palette)
            else
              _buildSheetStep(palette),

            if (_error != null) ...[
              const SizedBox(height: 20),
              Text(
                _error!,
                style: TextStyle(
                  color: palette.expense,
                  fontSize: 13,
                  height: 1.4,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  // ── Step 1 — sign in ────────────────────────────────────────────

  Widget _buildSignInStep(AppPalette palette) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SizedBox(
          height: 52,
          child: FilledButton(
            onPressed: _busy ? null : _signIn,
            style: FilledButton.styleFrom(
              backgroundColor: palette.ctaBackground,
              foregroundColor: palette.ctaForeground,
              disabledBackgroundColor: palette.ctaBackground.withValues(
                alpha: 0.5,
              ),
              disabledForegroundColor: palette.ctaForeground,
              elevation: 0,
              shape: const StadiumBorder(),
              textStyle: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
            child: _busy
                ? SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: palette.ctaForeground,
                    ),
                  )
                : const Text('Sign in with Google'),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          'The app will create a spreadsheet in your Google Drive. '
          'Only files it creates are accessible — no broad Drive access.',
          style: TextStyle(color: palette.inkMuted, fontSize: 12, height: 1.5),
        ),
      ],
    );
  }

  // ── Step 2 — connect sheet ──────────────────────────────────────

  Widget _buildSheetStep(AppPalette palette) {
    final user = AuthService.instance.currentUser;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (user != null) ...[
          _SignedInCard(user: user, palette: palette),
          const SizedBox(height: 20),
        ],

        SizedBox(
          height: 52,
          child: FilledButton(
            onPressed: _busy ? null : _createSheet,
            style: FilledButton.styleFrom(
              backgroundColor: palette.ctaBackground,
              foregroundColor: palette.ctaForeground,
              disabledBackgroundColor: palette.ctaBackground.withValues(
                alpha: 0.5,
              ),
              disabledForegroundColor: palette.ctaForeground,
              elevation: 0,
              shape: const StadiumBorder(),
              textStyle: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w600,
              ),
            ),
            child: _busy && !_showExistingSheetInput
                ? SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: palette.ctaForeground,
                    ),
                  )
                : const Text('Create new spreadsheet'),
          ),
        ),
        const SizedBox(height: 12),

        Center(
          child: TextButton(
            onPressed: _busy
                ? null
                : () => setState(
                    () => _showExistingSheetInput = !_showExistingSheetInput,
                  ),
            style: TextButton.styleFrom(
              foregroundColor: palette.inkMuted,
              minimumSize: const Size(44, 44),
              textStyle: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            child: Text(
              _showExistingSheetInput
                  ? 'Hide existing sheet'
                  : 'I already have one',
            ),
          ),
        ),

        if (_showExistingSheetInput) ...[
          const SizedBox(height: 8),
          Text(
            'SPREADSHEET ID',
            style: AppTypography.microLabel.copyWith(color: palette.inkMuted),
          ),
          const SizedBox(height: 8),
          _SheetIdField(controller: _sheetIdController, enabled: !_busy),
          const SizedBox(height: 10),
          Text(
            'Paste the ID from your spreadsheet URL '
            '(the part between /d/ and /edit).',
            style: TextStyle(
              color: palette.inkMuted,
              fontSize: 11.5,
              height: 1.4,
            ),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 48,
            child: OutlinedButton(
              onPressed: _busy ? null : _connectExisting,
              style: OutlinedButton.styleFrom(
                foregroundColor: palette.ink,
                side: BorderSide(color: palette.border),
                shape: const StadiumBorder(),
                textStyle: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
              child: _busy
                  ? SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: palette.inkMuted,
                      ),
                    )
                  : const Text('Connect'),
            ),
          ),
        ],
      ],
    );
  }
}

// ── Supporting widgets ──────────────────────────────────────────

class _SignedInCard extends StatelessWidget {
  const _SignedInCard({required this.user, required this.palette});

  final AuthUserInfo user;
  final AppPalette palette;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: palette.hairline),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: palette.border,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: Text(
              user.initials,
              style: TextStyle(
                color: palette.inkMuted,
                fontSize: 13,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user.displayName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.rowTitle.copyWith(
                    color: palette.ink,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  user.email,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppTypography.rowMeta.copyWith(
                    color: palette.inkMuted,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SheetIdField extends StatelessWidget {
  const _SheetIdField({required this.controller, required this.enabled});

  final TextEditingController controller;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: palette.border, width: 1),
    );

    return TextField(
      controller: controller,
      enabled: enabled,
      style: TextStyle(color: palette.ink, fontSize: 14),
      cursorColor: palette.ink,
      decoration: InputDecoration(
        hintText: '1BxiMVs0XRA5nFMdKvBdBZjgmUUqptlbs74OgvE2upms',
        hintStyle: TextStyle(color: palette.inkSubtle, fontSize: 13),
        filled: true,
        fillColor: palette.inputBackground,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        border: border,
        enabledBorder: border,
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(16),
          borderSide: BorderSide(color: palette.ink, width: 1.5),
        ),
      ),
    );
  }
}
