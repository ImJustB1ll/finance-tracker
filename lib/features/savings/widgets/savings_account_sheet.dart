import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../../../app/formatters.dart';
import '../../../app/theme/app_theme.dart';
import '../models/savings_account.dart';

class SavingsAccountSheetResult {
  const SavingsAccountSheetResult({
    this.updatedAccount,
    this.editRequested = false,
    this.deleteRequested = false,
  });

  final SavingsAccount? updatedAccount;
  final bool editRequested;
  final bool deleteRequested;
}

Future<SavingsAccountSheetResult?> showSavingsAccountSheet(
  BuildContext context, {
  required SavingsAccount account,
  required bool isBalanceVisible,
}) {
  return showModalBottomSheet<SavingsAccountSheetResult>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.35),
    builder: (_) => _SavingsAccountSheet(
      account: account,
      isBalanceVisible: isBalanceVisible,
    ),
  );
}

class _SavingsAccountSheet extends StatefulWidget {
  const _SavingsAccountSheet({
    required this.account,
    required this.isBalanceVisible,
  });

  final SavingsAccount account;
  final bool isBalanceVisible;

  @override
  State<_SavingsAccountSheet> createState() => _SavingsAccountSheetState();
}

class _SavingsAccountSheetState extends State<_SavingsAccountSheet> {
  final TextEditingController _amountController = TextEditingController();

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  double? get _parsedAmount =>
      double.tryParse(_amountController.text.trim().replaceAll(',', ''));

  bool get _canDeposit => (_parsedAmount ?? 0) > 0;

  String _amountString(double value) =>
      Money.isIdr ? value.toStringAsFixed(0) : value.toStringAsFixed(2);

  void _setAmount(double value) {
    _amountController.text = _amountString(value);
    setState(() {});
  }

  void _deposit() {
    if (!_canDeposit) return;

    final amount = _parsedAmount!;
    final now = DateTime.now();

    final updated = widget.account.copyWith(
      balance: widget.account.balance + amount,
      updatedAt: now,
      activity: [
        SavingsActivity(
          id: const Uuid().v4(),
          amount: amount,
          date: now,
          note: 'Added savings',
        ),
        ...widget.account.activity,
      ],
    );

    Navigator.of(context)
        .pop(SavingsAccountSheetResult(updatedAccount: updated));
  }

  Future<void> _confirmRemove() async {
    final palette = context.palette;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: palette.sheetBackground,
        title: Text(
          'Remove account?',
          style: TextStyle(
            color: palette.ink,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          '${widget.account.name} will be removed from Savings.',
          style: TextStyle(color: palette.inkMuted, fontSize: 14),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text('Cancel', style: TextStyle(color: palette.inkMuted)),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text('Remove', style: TextStyle(color: palette.expense)),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      Navigator.of(context)
          .pop(const SavingsAccountSheetResult(deleteRequested: true));
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final account = widget.account;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    final activity = [...account.activity]
      ..sort((a, b) => b.date.compareTo(a.date));
    final recent = activity.take(3).toList();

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
                  account.name,
                  style: TextStyle(
                    color: palette.ink,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  account.typeLabel,
                  style: TextStyle(
                    color: palette.inkMuted,
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 18),

                Text(
                  'Current balance',
                  style: AppTypography.rowMeta.copyWith(
                    color: palette.inkMuted,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.isBalanceVisible
                      ? Money.format(account.balance)
                      : '••••••••',
                  style: AppTypography.heroBalance.copyWith(
                    color: palette.ink,
                    fontSize: 30,
                  ),
                ),
                const SizedBox(height: 14),

                if (account.hasTarget) ...[
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Target',
                          style: AppTypography.rowMeta.copyWith(
                            color: palette.inkMuted,
                          ),
                        ),
                      ),
                      Text(
                        Money.formatWhole(account.targetAmount!),
                        style: AppTypography.rowMeta.copyWith(
                          color: palette.inkMuted,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  _ProgressBar(
                    fraction: account.targetProgress,
                    trackColor: palette.hairline,
                    fillColor: account.color,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          account.isTargetReached
                              ? 'Target reached'
                              : '${Money.formatWhole(account.targetRemaining)} to go',
                          style: TextStyle(
                            color: account.isTargetReached
                                ? palette.income
                                : palette.inkMuted,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      Text(
                        '${(account.targetProgress * 100).round()}%',
                        style: TextStyle(
                          color: palette.inkMuted,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          fontFeatures: const [FontFeature.tabularFigures()],
                        ),
                      ),
                    ],
                  ),
                ] else
                  Text(
                    'No target set',
                    style: AppTypography.rowMeta.copyWith(
                      color: palette.inkMuted,
                    ),
                  ),

                const SizedBox(height: 20),
                const _MicroLabel('ADD SAVINGS'),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _QuickPill(
                      label: Money.formatWhole(100000),
                      onTap: () => _setAmount(100000),
                    ),
                    _QuickPill(
                      label: Money.formatWhole(500000),
                      onTap: () => _setAmount(500000),
                    ),
                    if (account.hasTarget && account.targetRemaining > 0)
                      _QuickPill(
                        label: 'To target',
                        onTap: () => _setAmount(account.targetRemaining),
                      ),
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

                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton(
                    onPressed: _canDeposit ? _deposit : null,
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
                    child: const Text('Add Savings'),
                  ),
                ),

                if (recent.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  const _MicroLabel('RECENT ACTIVITY'),
                  const SizedBox(height: 6),
                  for (var i = 0; i < recent.length; i++) ...[
                    _ActivityRow(
                      activity: recent[i],
                      isBalanceVisible: widget.isBalanceVisible,
                    ),
                    if (i != recent.length - 1)
                      Container(height: 1, color: palette.hairline),
                  ],
                ],

                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 48,
                  child: OutlinedButton(
                    onPressed: () => Navigator.of(
                      context,
                    ).pop(const SavingsAccountSheetResult(editRequested: true)),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: palette.ink,
                      side: BorderSide(color: palette.border),
                      shape: const StadiumBorder(),
                      textStyle: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    child: const Text('Edit account'),
                  ),
                ),
                const SizedBox(height: 6),
                Center(
                  child: TextButton(
                    onPressed: _confirmRemove,
                    style: TextButton.styleFrom(
                      foregroundColor: palette.expense,
                      minimumSize: const Size(44, 44),
                      textStyle: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                    child: const Text('Remove account'),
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

class _ActivityRow extends StatelessWidget {
  const _ActivityRow({required this.activity, required this.isBalanceVisible});

  final SavingsActivity activity;
  final bool isBalanceVisible;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final label = activity.note.trim().isEmpty
        ? Dates.short(activity.date)
        : '${Dates.short(activity.date)} • ${activity.note}';

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: AppTypography.rowMeta.copyWith(
                color: palette.inkMuted,
                fontSize: 12.5,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Text(
            isBalanceVisible ? Money.format(activity.amount) : '••••••',
            style: AppTypography.rowAmount.copyWith(
              color: palette.ink,
              fontSize: 13.5,
            ),
          ),
        ],
      ),
    );
  }
}

class _ProgressBar extends StatelessWidget {
  const _ProgressBar({
    required this.fraction,
    required this.trackColor,
    required this.fillColor,
  });

  final double fraction;
  final Color trackColor;
  final Color fillColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 4,
      width: double.infinity,
      decoration: BoxDecoration(
        color: trackColor,
        borderRadius: BorderRadius.circular(2),
      ),
      child: Align(
        alignment: Alignment.centerLeft,
        child: FractionallySizedBox(
          widthFactor: fraction.clamp(0.0, 1.0),
          child: Container(
            height: 4,
            decoration: BoxDecoration(
              color: fillColor,
              borderRadius: BorderRadius.circular(2),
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

class _QuickPill extends StatelessWidget {
  const _QuickPill({required this.label, required this.onTap});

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
