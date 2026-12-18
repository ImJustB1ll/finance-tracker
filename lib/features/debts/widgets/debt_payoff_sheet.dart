import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../../../app/formatters.dart';
import '../../../app/theme/app_theme.dart';
import '../models/debt_item.dart';

class DebtPayoffResult {
  const DebtPayoffResult({
    this.updatedDebt,
    this.paymentAmount = 0,
    this.recordToBalance = false,
    this.editRequested = false,
  });

  final DebtItem? updatedDebt;
  final double paymentAmount;
  final bool recordToBalance;
  final bool editRequested;
}

Future<DebtPayoffResult?> showDebtPayoffSheet(
  BuildContext context, {
  required DebtItem debt,
  required bool isBalanceVisible,
}) {
  return showModalBottomSheet<DebtPayoffResult>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.35),
    builder: (_) =>
        _DebtPayoffSheet(debt: debt, isBalanceVisible: isBalanceVisible),
  );
}

class _DebtPayoffSheet extends StatefulWidget {
  const _DebtPayoffSheet({required this.debt, required this.isBalanceVisible});

  final DebtItem debt;
  final bool isBalanceVisible;

  @override
  State<_DebtPayoffSheet> createState() => _DebtPayoffSheetState();
}

class _DebtPayoffSheetState extends State<_DebtPayoffSheet> {
  final TextEditingController _amountController = TextEditingController();
  bool _recordToBalance = true;

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  double? get _parsedAmount =>
      double.tryParse(_amountController.text.trim().replaceAll(',', ''));

  bool get _canSubmit => (_parsedAmount ?? 0) > 0 && !widget.debt.isPaid;

  String _amountString(double value) {
    return Money.isIdr ? value.toStringAsFixed(0) : value.toStringAsFixed(2);
  }

  void _setFraction(double fraction) {
    final value = widget.debt.remainingAmount * fraction;
    _amountController.text = _amountString(value);
    setState(() {});
  }

  void _submit() {
    if (!_canSubmit) return;

    final requested = _parsedAmount!;
    final payment = math.min(requested, widget.debt.remainingAmount);
    final nextRemaining = math.max(0.0, widget.debt.remainingAmount - payment);

    final updated = widget.debt.copyWith(
      remainingAmount: nextRemaining,
      status: nextRemaining <= 0 ? DebtStatus.lunas : DebtStatus.belumLunas,
      updatedAt: DateTime.now(),
    );

    Navigator.of(context).pop(
      DebtPayoffResult(
        updatedDebt: updated,
        paymentAmount: payment,
        recordToBalance: _recordToBalance,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final debt = widget.debt;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    final statusColor = debt.isPaid
        ? palette.income
        : debt.isOverdue
        ? palette.expense
        : debt.isDueSoon
        ? palette.warning
        : palette.inkMuted;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        decoration: BoxDecoration(
          color: palette.sheetBackground,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _CloseButton(onTap: () => Navigator.of(context).pop()),
                const SizedBox(height: 18),

                Text(
                  debt.partyName,
                  style: TextStyle(
                    color: palette.ink,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '${debt.typeLabel} • ${debt.dueLabel}',
                  style: TextStyle(
                    color: statusColor,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
                const SizedBox(height: 18),

                Text(
                  debt.isPaid ? 'Paid in full' : 'Remaining balance',
                  style: AppTypography.rowMeta.copyWith(
                    color: palette.inkMuted,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.isBalanceVisible
                      ? Money.format(debt.remainingAmount)
                      : '••••••••',
                  style: AppTypography.heroBalance.copyWith(
                    color: palette.ink,
                    fontSize: 32,
                  ),
                ),

                if (!debt.isPaid) ...[
                  const SizedBox(height: 20),
                  const _MicroLabel('PAYMENT AMOUNT'),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      _PillChip(label: '25%', onTap: () => _setFraction(0.25)),
                      _PillChip(label: '50%', onTap: () => _setFraction(0.5)),
                      _PillChip(label: 'Full', onTap: () => _setFraction(1.0)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _SheetTextField(
                    controller: _amountController,
                    hint: '0',
                    prefixText: Money.isIdr ? 'Rp ' : '\$ ',
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                  const SizedBox(height: 16),

                  Container(
                    padding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: palette.border),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Record to Account Balance',
                                style: TextStyle(
                                  color: palette.ink,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                              const SizedBox(height: 2),
                              Text(
                                debt.type == DebtType.hutang
                                    ? 'Creates a linked expense transaction.'
                                    : 'Creates a linked income transaction.',
                                style: TextStyle(
                                  color: palette.inkMuted,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Switch.adaptive(
                          value: _recordToBalance,
                          onChanged: (v) =>
                              setState(() => _recordToBalance = v),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),

                  SizedBox(
                    width: double.infinity,
                    height: 52,
                    child: FilledButton(
                      onPressed: _canSubmit ? _submit : null,
                      style: FilledButton.styleFrom(
                        backgroundColor: palette.ctaBackground,
                        foregroundColor: palette.ctaForeground,
                        disabledBackgroundColor: palette.border,
                        disabledForegroundColor: palette.inkMuted,
                        elevation: 0,
                        shape: const StadiumBorder(),
                        textStyle: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      child: const Text('Record Payment'),
                    ),
                  ),
                ] else ...[
                  const SizedBox(height: 16),
                ],

                const SizedBox(height: 8),
                Center(
                  child: TextButton(
                    onPressed: () =>
                        Navigator.of(context)
                            .pop(const DebtPayoffResult(editRequested: true)),
                    style: TextButton.styleFrom(
                      foregroundColor: palette.inkMuted,
                      minimumSize: const Size(44, 44),
                      textStyle: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    child: const Text('Edit details'),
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

class _CloseButton extends StatelessWidget {
  const _CloseButton({required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return SizedBox(
      width: 44,
      height: 44,
      child: Material(
        color: Colors.transparent,
        shape: const CircleBorder(),
        child: InkWell(
          onTap: onTap,
          customBorder: const CircleBorder(),
          child: Center(
            child: Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: palette.border, width: 1),
              ),
              child: Icon(Icons.close_rounded, size: 20, color: palette.ink),
            ),
          ),
        ),
      ),
    );
  }
}

class _MicroLabel extends StatelessWidget {
  const _MicroLabel(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Text(
      text,
      style: AppTypography.microLabel.copyWith(color: context.palette.inkMuted),
    );
  }
}

class _PillChip extends StatelessWidget {
  const _PillChip({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Material(
      color: Colors.transparent,
      shape: StadiumBorder(side: BorderSide(color: palette.border, width: 1)),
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
              color: palette.ink,
              fontSize: 13.5,
              fontWeight: FontWeight.w500,
              fontFeatures: const [FontFeature.tabularFigures()],
            ),
          ),
        ),
      ),
    );
  }
}

class _SheetTextField extends StatelessWidget {
  const _SheetTextField({
    required this.controller,
    required this.hint,
    this.prefixText,
    this.keyboardType,
    this.onChanged,
  });

  final TextEditingController controller;
  final String hint;
  final String? prefixText;
  final TextInputType? keyboardType;
  final ValueChanged<String>? onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(16),
      borderSide: BorderSide(color: palette.border, width: 1),
    );

    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      onChanged: onChanged,
      style: TextStyle(
        color: palette.ink,
        fontSize: 16,
        fontFeatures: const [FontFeature.tabularFigures()],
      ),
      cursorColor: palette.ink,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: palette.inkSubtle, fontSize: 16),
        prefixText: prefixText,
        prefixStyle: TextStyle(color: palette.inkMuted, fontSize: 16),
        filled: true,
        fillColor: palette.inputBackground,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 16,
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
