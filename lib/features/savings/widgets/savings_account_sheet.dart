import 'package:finance_tracker/core/models/account_record.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../../app/formatters.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/models/tx_record.dart';
import '../../../core/providers/finance_provider.dart';

class SavingsAccountSheetResult {
  const SavingsAccountSheetResult({
    this.addSavingsTransaction,
    this.editRequested = false,
    this.deleteAccountRequested = false,
  });

  final TransactionRecord? addSavingsTransaction;
  final bool editRequested;
  final bool deleteAccountRequested;
}

Future<SavingsAccountSheetResult?> showSavingsAccountSheet(
  BuildContext context, {
  required SavingsAccountView view,
  required bool isBalanceVisible,
}) {
  return showModalBottomSheet<SavingsAccountSheetResult>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.35),
    builder: (_) =>
        _SavingsAccountSheet(view: view, isBalanceVisible: isBalanceVisible),
  );
}

class _SavingsAccountSheet extends StatefulWidget {
  const _SavingsAccountSheet({
    required this.view,
    required this.isBalanceVisible,
  });

  final SavingsAccountView view;
  final bool isBalanceVisible;

  @override
  State<_SavingsAccountSheet> createState() => _SavingsAccountSheetState();
}

class _SavingsAccountSheetState extends State<_SavingsAccountSheet> {
  final TextEditingController _amountController = TextEditingController();
  String? _sourceAccountId;

  @override
  void initState() {
    super.initState();
    final sources = _eligibleSources(context.read<FinanceProvider>());
    if (sources.isNotEmpty) {
      _sourceAccountId = sources.first.id;
    }
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  List<_SourceOption> _eligibleSources(FinanceProvider p) {
    return p.activeAccounts
        .where((a) => a.id != widget.view.account.id)
        .map((a) => _SourceOption(id: a.id, nama: a.nama))
        .toList();
  }

  double? get _parsedAmount =>
      double.tryParse(_amountController.text.trim().replaceAll(',', ''));

  bool get _canAddSavings =>
      _sourceAccountId != null && (_parsedAmount ?? 0) > 0;

  String _amountString(double value) =>
      Money.isIdr ? value.toStringAsFixed(0) : value.toStringAsFixed(2);

  void _setAmount(double value) {
    _amountController.text = _amountString(value);
    setState(() {});
  }

  void _addSavings() {
    if (!_canAddSavings) return;

    final amount = _parsedAmount!;
    final now = DateTime.now();

    final tx = TransactionRecord(
      id: const Uuid().v4(),
      tanggal: now,
      tipe: TxType.transfer,
      akunAsalId: _sourceAccountId,
      akunTujuanId: widget.view.account.id,
      nominal: amount,
      catatan: 'Savings deposit',
      updatedAt: now,
    );

    Navigator.of(context)
        .pop(SavingsAccountSheetResult(addSavingsTransaction: tx));
  }

  Future<void> _confirmRemove() async {
    final palette = context.palette;
    final name = widget.view.account.nama;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: palette.sheetBackground,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: Text(
          'Remove account?',
          style: TextStyle(
            color: palette.ink,
            fontSize: 18,
            fontWeight: FontWeight.w700,
          ),
        ),
        content: Text(
          '$name will be removed from Savings. If this account has '
          'transactions, it will be archived instead of deleted.',
          style: TextStyle(color: palette.inkMuted, fontSize: 14, height: 1.4),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text('Cancel', style: TextStyle(color: palette.inkMuted)),
          ),
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(
              'Remove',
              style: TextStyle(
                color: palette.expense,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );

    if (confirmed == true && mounted) {
      Navigator.of(context)
          .pop(const SavingsAccountSheetResult(deleteAccountRequested: true));
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final provider = context.watch<FinanceProvider>();
    final view = widget.view;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final balanceVisible = widget.isBalanceVisible;

    final sources = _eligibleSources(provider);

    // Recent activity — transactions touching this account, newest first.
    // Cap at 10 for a fuller history view; the sheet scrolls.
    final activities =
        provider.transactions
            .where(
              (tx) =>
                  tx.akunTujuanId == view.account.id ||
                  tx.akunAsalId == view.account.id,
            )
            .toList()
          ..sort((a, b) => b.tanggal.compareTo(a.tanggal));
    final recent = activities.take(10).toList();

    // Over-target indicator
    final overAmount = view.hasTarget
        ? (view.balance - view.targetAmount!).clamp(0.0, double.infinity)
        : 0.0;
    final isOverTarget = view.hasTarget && overAmount > 0;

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
                  view.account.nama,
                  style: TextStyle(
                    color: palette.ink,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  view.account.tipe.label,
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
                  balanceVisible ? Money.format(view.balance) : '••••••••',
                  style: AppTypography.heroBalance.copyWith(
                    color: palette.ink,
                    fontSize: 30,
                  ),
                ),
                const SizedBox(height: 14),

                // ── Target section (masked consistently) ────────
                if (view.hasTarget) ...[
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
                        balanceVisible
                            ? Money.formatWhole(view.targetAmount!)
                            : '••••',
                        style: AppTypography.rowMeta.copyWith(
                          color: palette.inkMuted,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  _ProgressBar(
                    fraction: view.targetProgress,
                    trackColor: palette.hairline,
                    fillColor: view.meta.color,
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          view.isTargetReached
                              ? (isOverTarget && balanceVisible
                                    ? 'Over target by ${Money.formatWhole(overAmount)}'
                                    : 'Target reached')
                              : balanceVisible
                              ? '${Money.formatWhole(view.targetRemaining)} to go'
                              : '•••• to go',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: view.isTargetReached
                                ? palette.income
                                : palette.inkMuted,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        '${(view.targetProgress * 100).round()}%',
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

                // ── Add Savings ─────────────────────────────
                if (sources.isNotEmpty) ...[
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
                      if (view.hasTarget && view.targetRemaining > 0)
                        _QuickPill(
                          label: 'To target',
                          onTap: () => _setAmount(view.targetRemaining),
                        ),
                    ],
                  ),
                  const SizedBox(height: 12),

                  const _MicroLabel('FROM ACCOUNT'),
                  const SizedBox(height: 8),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (var i = 0; i < sources.length; i++) ...[
                          _PillChip(
                            label: sources[i].nama,
                            selected: _sourceAccountId == sources[i].id,
                            onTap: () => setState(
                              () => _sourceAccountId = sources[i].id,
                            ),
                          ),
                          if (i != sources.length - 1) const SizedBox(width: 8),
                        ],
                      ],
                    ),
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
                      onPressed: _canAddSavings ? _addSavings : null,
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
                ] else ...[
                  Text(
                    'Create another account in Settings to record '
                    'transfers into savings.',
                    style: TextStyle(
                      color: palette.inkMuted,
                      fontSize: 12,
                      height: 1.4,
                    ),
                  ),
                ],

                // ── Recent activity ─────────────────────────
                if (recent.isNotEmpty) ...[
                  const SizedBox(height: 20),
                  const _MicroLabel('RECENT ACTIVITY'),
                  const SizedBox(height: 6),
                  for (var i = 0; i < recent.length; i++) ...[
                    _ActivityRow(
                      tx: recent[i],
                      savingsAccountId: view.account.id,
                      isBalanceVisible: balanceVisible,
                    ),
                    if (i != recent.length - 1)
                      Container(height: 1, color: palette.hairline),
                  ],
                  if (activities.length > recent.length) ...[
                    const SizedBox(height: 8),
                    Center(
                      child: Text(
                        'Showing ${recent.length} of ${activities.length}',
                        style: TextStyle(color: palette.inkMuted, fontSize: 11),
                      ),
                    ),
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

class _SourceOption {
  const _SourceOption({required this.id, required this.nama});
  final String id;
  final String nama;
}

class _ActivityRow extends StatelessWidget {
  const _ActivityRow({
    required this.tx,
    required this.savingsAccountId,
    required this.isBalanceVisible,
  });

  final TransactionRecord tx;
  final String savingsAccountId;
  final bool isBalanceVisible;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final isInflow = tx.akunTujuanId == savingsAccountId;

    final label = tx.catatan.trim().isEmpty
        ? '${Dates.short(tx.tanggal)} • ${isInflow ? 'In' : 'Out'}'
        : '${Dates.short(tx.tanggal)} • ${tx.catatan}';

    final amountColor = isInflow ? palette.income : palette.ink;
    final sign = isInflow ? '+' : '-';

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
            isBalanceVisible ? '$sign${Money.format(tx.nominal)}' : '••••••',
            style: AppTypography.rowAmount.copyWith(
              color: amountColor,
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

class _PillChip extends StatelessWidget {
  const _PillChip({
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
            ),
          ),
        ),
      ),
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
