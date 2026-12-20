import 'package:material_ui/material_ui.dart';

import '../../../app/formatters.dart';
import '../../../app/theme/app_theme.dart';
import '../models/savings_account.dart';
import '../widgets/savings_account_sheet.dart';
import '../widgets/savings_form_sheet.dart';
import '../widgets/savings_wallet_stack.dart';

class SavingsScreen extends StatelessWidget {
  const SavingsScreen({
    super.key,
    required this.accounts,
    required this.onAccountsChanged,
    required this.isBalanceVisible,
  });

  final List<SavingsAccount> accounts;
  final ValueChanged<List<SavingsAccount>> onAccountsChanged;
  final bool isBalanceVisible;

  double get _totalSaved =>
      accounts.fold<double>(0, (sum, account) => sum + account.balance);

  void _showMessage(BuildContext context, String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
      );
  }

  Future<void> _openForm(
    BuildContext context, {
    SavingsAccount? existing,
  }) async {
    final result = await showSavingsFormSheet(context, existing: existing);
    if (!context.mounted || result == null) return;

    final updated = [...accounts];
    final index = updated.indexWhere((a) => a.id == result.item.id);
    if (index >= 0) {
      updated[index] = result.item;
    } else {
      updated.insert(0, result.item);
    }
    onAccountsChanged(updated);

    _showMessage(
      context,
      result.isNew ? 'Savings account added.' : 'Savings account updated.',
    );
  }

  Future<void> _openAccount(
    BuildContext context,
    SavingsAccount account,
  ) async {
    final result = await showSavingsAccountSheet(
      context,
      account: account,
      isBalanceVisible: isBalanceVisible,
    );
    if (!context.mounted || result == null) return;

    if (result.editRequested) {
      await _openForm(context, existing: account);
      return;
    }

    if (result.deleteRequested) {
      final updated = accounts.where((a) => a.id != account.id).toList();
      onAccountsChanged(updated);
      _showMessage(context, '${account.name} removed.');
      return;
    }

    final updatedAccount = result.updatedAccount;
    if (updatedAccount == null) return;

    final updated = [...accounts];
    final index = updated.indexWhere((a) => a.id == updatedAccount.id);
    if (index >= 0) updated[index] = updatedAccount;
    onAccountsChanged(updated);

    _showMessage(context, 'Savings added to ${updatedAccount.name}.');
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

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
                        ? Money.format(_totalSaved)
                        : '••••••',
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: _SummaryMetric(
                    label: 'Accounts',
                    value: '${accounts.length}',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),

            if (accounts.isEmpty)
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
                accounts: accounts,
                isBalanceVisible: isBalanceVisible,
                onTapAccount: (account) => _openAccount(context, account),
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
