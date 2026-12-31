import 'package:flutter/services.dart' show HapticFeedback;
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import '../../../app/formatters.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/models/debt_record.dart';
import '../../../core/providers/finance_provider.dart';
import '../models/debt_item.dart';
import '../widgets/debt_form_sheet.dart';
import '../widgets/debt_list_row.dart';
import '../widgets/debt_payoff_sheet.dart';

enum _DebtFilter { active, debts, receivables, paid }

extension on _DebtFilter {
  String get label {
    switch (this) {
      case _DebtFilter.active:
        return 'Active';
      case _DebtFilter.debts:
        return 'Debts';
      case _DebtFilter.receivables:
        return 'Receivables';
      case _DebtFilter.paid:
        return 'Paid';
    }
  }
}

class DebtsScreen extends StatefulWidget {
  const DebtsScreen({super.key, required this.isBalanceVisible});

  final bool isBalanceVisible;

  @override
  State<DebtsScreen> createState() => _DebtsScreenState();
}

class _DebtsScreenState extends State<DebtsScreen> {
  _DebtFilter _filter = _DebtFilter.active;

  List<DebtRecord> _filtered(List<DebtRecord> all) {
    final list = all.where((d) {
      switch (_filter) {
        case _DebtFilter.active:
          return !d.isPaid;
        case _DebtFilter.debts:
          return d.tipe == DebtType.hutang && !d.isPaid;
        case _DebtFilter.receivables:
          return d.tipe == DebtType.piutang && !d.isPaid;
        case _DebtFilter.paid:
          return d.isPaid;
      }
    }).toList();

    if (_filter == _DebtFilter.paid) {
      list.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    } else {
      list.sort((a, b) {
        if (a.jatuhTempo == null && b.jatuhTempo == null) return 0;
        if (a.jatuhTempo == null) return 1;
        if (b.jatuhTempo == null) return -1;
        return a.jatuhTempo!.compareTo(b.jatuhTempo!);
      });
    }
    return list;
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
      );
  }

  Future<void> _openForm({DebtRecord? existing}) async {
    final result = await showDebtFormSheet(context, existing: existing);
    if (!mounted || result == null) return;

    final provider = context.read<FinanceProvider>();
    await provider.saveDebt(result.debt);
    if (result.linkedTransaction != null) {
      await provider.saveTransaction(result.linkedTransaction!);
    }

    if (!mounted) return;
    final typeLabel = result.debt.typeLabel;
    if (result.isNew) {
      _showMessage(
        result.linkedTransaction != null
            ? '$typeLabel added · Linked transaction recorded.'
            : '$typeLabel added.',
      );
    } else {
      _showMessage('$typeLabel updated.');
    }
  }

  Future<void> _openPayoff(DebtRecord debt) async {
    final result = await showDebtPayoffSheet(
      context,
      debt: debt,
      isBalanceVisible: widget.isBalanceVisible,
    );
    if (!mounted || result == null) return;

    if (result.editRequested) {
      await _openForm(existing: debt);
      return;
    }

    final updatedDebt = result.updatedDebt;
    if (updatedDebt == null) return;

    final provider = context.read<FinanceProvider>();
    await provider.saveDebt(updatedDebt);
    if (result.linkedTransaction != null) {
      await provider.saveTransaction(result.linkedTransaction!);
    }

    if (!mounted) return;
    final linked = result.linkedTransaction != null
        ? ' Linked transaction added.'
        : '';
    if (updatedDebt.isPaid) {
      _showMessage(
        'Payment recorded · ${updatedDebt.pihak} marked as paid.$linked',
      );
    } else {
      _showMessage(
        'Payment recorded · ${Money.format(updatedDebt.sisaNominal)} '
        'remaining.$linked',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final provider = context.watch<FinanceProvider>();
    final debts = provider.debts;

    final totalActiveDebt = debts
        .where((d) => d.tipe == DebtType.hutang && !d.isPaid)
        .fold<double>(0, (sum, d) => sum + d.sisaNominal);

    final totalActiveReceivables = debts
        .where((d) => d.tipe == DebtType.piutang && !d.isPaid)
        .fold<double>(0, (sum, d) => sum + d.sisaNominal);

    final items = _filtered(debts);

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
                    'Debts & Loans',
                    style: TextStyle(
                      color: palette.ink,
                      fontSize: 28,
                      fontWeight: FontWeight.w700,
                      letterSpacing: -0.6,
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                _NewButton(onTap: () => _openForm()),
              ],
            ),
            const SizedBox(height: 20),

            Row(
              children: [
                Expanded(
                  child: _SummaryMetric(
                    label: 'You owe',
                    amount: totalActiveDebt,
                    isBalanceVisible: widget.isBalanceVisible,
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: _SummaryMetric(
                    label: 'Owed to you',
                    amount: totalActiveReceivables,
                    isBalanceVisible: widget.isBalanceVisible,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),

            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final filter in _DebtFilter.values) ...[
                    _FilterPill(
                      label: filter.label,
                      selected: _filter == filter,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() => _filter = filter);
                      },
                    ),
                    if (filter != _DebtFilter.values.last)
                      const SizedBox(width: 8),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 12),

            if (items.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 32),
                child: Center(
                  child: Column(
                    children: [
                      Text(
                        _filter == _DebtFilter.paid
                            ? 'No paid items yet'
                            : 'No items in this view',
                        style: TextStyle(color: palette.inkMuted, fontSize: 14),
                      ),
                      if (_filter != _DebtFilter.paid) ...[
                        const SizedBox(height: 12),
                        OutlinedButton(
                          onPressed: () => _openForm(),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: palette.ink,
                            side: BorderSide(color: palette.border),
                            minimumSize: const Size(44, 44),
                            shape: const StadiumBorder(),
                          ),
                          child: const Text('Add Debt or Receivable'),
                        ),
                      ],
                    ],
                  ),
                ),
              )
            else
              for (var i = 0; i < items.length; i++) ...[
                DebtListRow(
                  debt: items[i],
                  isBalanceVisible: widget.isBalanceVisible,
                  onTap: () => _openPayoff(items[i]),
                ),
                if (i != items.length - 1)
                  Container(height: 1, color: palette.hairline),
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
  const _SummaryMetric({
    required this.label,
    required this.amount,
    required this.isBalanceVisible,
  });

  final String label;
  final double amount;
  final bool isBalanceVisible;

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
            isBalanceVisible ? Money.formatWhole(amount) : '••••••',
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

class _FilterPill extends StatelessWidget {
  const _FilterPill({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Material(
      color: selected ? palette.ctaBackground : Colors.transparent,
      shape: StadiumBorder(
        side: BorderSide(
          color: selected ? palette.ctaBackground : palette.border,
          width: 1,
        ),
      ),
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: Container(
          height: 44,
          padding: const EdgeInsets.symmetric(horizontal: 16),
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              color: selected ? palette.ctaForeground : palette.ink,
              fontSize: 13.5,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ),
    );
  }
}
