import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../app/formatters.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/providers/finance_provider.dart';
import '../widgets/savings_account_sheet.dart';
import '../widgets/savings_form_sheet.dart';
import '../widgets/savings_wallet_stack.dart';

class SavingsScreen extends StatelessWidget {
  const SavingsScreen({super.key, required this.isBalanceVisible});

  final bool isBalanceVisible;

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
      );
  }

  Future<void> _openForm(
    BuildContext context, {
    SavingsAccountView? existing,
  }) async {
    final result = await showSavingsFormSheet(
      context,
      existingAccount: existing?.account,
      existingMeta: existing?.meta,
    );
    if (!context.mounted || result == null) return;

    final provider = context.read<FinanceProvider>();
    await provider.saveAccount(result.account);
    await provider.saveSavingsMeta(result.meta);

    if (!context.mounted) return;
    _showMessage(
      context,
      result.isNew ? 'Savings account added.' : 'Savings account updated.',
    );
  }

  Future<void> _openAccount(
    BuildContext context,
    SavingsAccountView view,
  ) async {
    final result = await showSavingsAccountSheet(
      context,
      view: view,
      isBalanceVisible: isBalanceVisible,
    );
    if (!context.mounted || result == null) return;

    final provider = context.read<FinanceProvider>();

    if (result.editRequested) {
      await _openForm(context, existing: view);
      return;
    }

    if (result.deleteAccountRequested) {
      await provider.deleteAccount(view.account.id);
      if (!context.mounted) return;
      _showMessage(context, '${view.account.nama} removed.');
      return;
    }

    final tx = result.addSavingsTransaction;
    if (tx != null) {
      await provider.saveTransaction(tx);
      if (!context.mounted) return;
      _showMessage(context, 'Savings added to ${view.account.nama}.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final provider = context.watch<FinanceProvider>();
    final views = provider.savingsAccounts;
    final totalSaved = provider.totalSavings;

    return ColoredBox(
      color: palette.canvas,
      child: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 132),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    'Savings',
                    style: TextStyle(
                      color: palette.ink,
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.6,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                _NewButton(onTap: () => _openForm(context)),
              ],
            ),
            const SizedBox(height: 20),

            Row(
              children: [
                Expanded(
                  child: _SummaryMetric(
                    label: 'Total saved',
                    value: isBalanceVisible
                        ? Money.format(totalSaved)
                        : '••••••',
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: _SummaryMetric(
                    label: 'Accounts',
                    value: '${views.length}',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),

            if (views.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 32),
                child: Center(
                  child: Column(
                    children: [
                      Text(
                        'No savings accounts yet',
                        style: TextStyle(color: palette.inkMuted, fontSize: 14),
                      ),
                      const SizedBox(height: 12),
                      OutlinedButton(
                        onPressed: () => _openForm(context),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: palette.ink,
                          side: BorderSide(color: palette.border),
                          minimumSize: const Size(44, 44),
                          shape: const StadiumBorder(),
                        ),
                        child: const Text('Add Savings Account'),
                      ),
                    ],
                  ),
                ),
              )
            else ...[
              SavingsWalletStack(
                accounts: views,
                isBalanceVisible: isBalanceVisible,
                onTapAccount: (view) => _openAccount(context, view),
              ),
              const SizedBox(height: 12),
              Center(
                child: Text(
                  'Tap a card to manage this account',
                  style: TextStyle(color: palette.inkMuted, fontSize: 12),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// ── Local helpers ────────────────────────────────────────────────

class _NewButton extends StatelessWidget {
  const _NewButton({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Material(
      color: palette.ctaBackground,
      shape: const StadiumBorder(),
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: Container(
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.add_rounded, size: 18, color: palette.ctaForeground),
              const SizedBox(width: 4),
              Text(
                'New',
                style: TextStyle(
                  color: palette.ctaForeground,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryMetric extends StatelessWidget {
  const _SummaryMetric({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: AppTypography.rowMeta.copyWith(color: palette.inkMuted),
        ),
        const SizedBox(height: 2),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: Alignment.centerLeft,
          child: Text(
            value,
            style: AppTypography.cardValue.copyWith(
              color: palette.ink,
              fontSize: 21,
            ),
          ),
        ),
      ],
    );
  }
}
