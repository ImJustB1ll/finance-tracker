import 'package:finance_tracker/app/theme/app_colors.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../../app/formatters.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/models/debt_record.dart';
import '../../../core/models/tx_record.dart';
import '../../../core/providers/finance_provider.dart';
import '../models/debt_item.dart';

class DebtFormResult {
  const DebtFormResult({
    required this.debt,
    this.linkedTransaction,
    this.isNew = false,
  });

  final DebtRecord debt;
  final TransactionRecord? linkedTransaction;
  final bool isNew;
}

Future<DebtFormResult?> showDebtFormSheet(
  BuildContext context, {
  DebtRecord? existing,
}) {
  return showModalBottomSheet<DebtFormResult>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.35),
    builder: (_) => _DebtFormSheet(existing: existing),
  );
}

class _DebtFormSheet extends StatefulWidget {
  const _DebtFormSheet({this.existing});
  final DebtRecord? existing;

  @override
  State<_DebtFormSheet> createState() => _DebtFormSheetState();
}

class _DebtFormSheetState extends State<_DebtFormSheet> {
  late final TextEditingController _partyController;
  late final TextEditingController _amountController;
  late final TextEditingController _noteController;

  late DebtType _tipe;
  DateTime? _dueDate;

  bool _recordToBalance = true;
  String? _selectedAccountId;

  bool get _isNew => widget.existing == null;

  bool get _hasPartialPayment {
    final e = widget.existing;
    if (e == null) return false;
    return e.paidAmount > 0 && !e.isPaid;
  }

  bool get _isFullyPaid => widget.existing?.isPaid ?? false;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _partyController = TextEditingController(text: e?.pihak ?? '');
    _amountController = TextEditingController(
      text: e == null
          ? ''
          : (e.isPaid
                ? ''
                : (e.paidAmount > 0
                      ? _amountString(e.sisaNominal)
                      : _amountString(e.nominalAwal))),
    );
    _noteController = TextEditingController(text: e?.catatan ?? '');
    _tipe = e?.tipe ?? DebtType.hutang;
    _dueDate = e?.jatuhTempo;

    // Default the linked-account selector to the first active account
    // (only used for new debts — the toggle is hidden on edit).
    final accounts = context.read<FinanceProvider>().activeAccounts;
    if (accounts.isNotEmpty) {
      _selectedAccountId = accounts.first.id;
      _recordToBalance = true;
    } else {
      _selectedAccountId = null;
      _recordToBalance = false;
    }
  }

  @override
  void dispose() {
    _partyController.dispose();
    _amountController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  String _amountString(double value) =>
      Money.isIdr ? value.toStringAsFixed(0) : value.toStringAsFixed(2);

  double? get _parsedAmount =>
      double.tryParse(_amountController.text.trim().replaceAll(',', ''));

  /// Amount fields are locked when a debt is either fully paid OR has
  /// linked transactions. This prevents:
  /// - wiping `nominalAwal` when editing a Lunas debt
  /// - drifting `nominalAwal` away from linked Transaksi rows
  bool _isAmountLocked(bool hasLinked) {
    if (_isNew) return false;
    return _isFullyPaid || hasLinked;
  }

  bool _canSubmitWith(bool hasLinked) {
    if (_partyController.text.trim().isEmpty) return false;

    // Metadata-only edit — amount doesn't need validation.
    if (!_isNew && _isAmountLocked(hasLinked)) return true;

    final amount = _parsedAmount;
    if (amount == null || amount <= 0) return false;
    if (_isNew && _recordToBalance && _selectedAccountId == null) return false;
    return true;
  }

  bool _isOffsetDays(int days) {
    if (_dueDate == null) return false;
    final today = DateTime.now();
    final current = DateTime(today.year, today.month, today.day);
    final target = current.add(Duration(days: days));
    final d = _dueDate!;
    return d.year == target.year &&
        d.month == target.month &&
        d.day == target.day;
  }

  bool get _isCustomDue {
    if (_dueDate == null) return false;
    return !_isOffsetDays(3) && !_isOffsetDays(7) && !_isOffsetDays(30);
  }

  void _setOffsetDays(int days) {
    final today = DateTime.now();
    final current = DateTime(today.year, today.month, today.day);
    setState(() => _dueDate = current.add(Duration(days: days)));
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final initial = _dueDate ?? now.add(const Duration(days: 7));
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null) {
      setState(
        () => _dueDate = DateTime(picked.year, picked.month, picked.day),
      );
    }
  }

  void _submit() {
    final provider = context.read<FinanceProvider>();
    final hasLinked =
        widget.existing != null &&
        provider.transactions.any((t) => t.hutangId == widget.existing!.id);
    if (!_canSubmitWith(hasLinked)) return;

    final note = _noteController.text.trim();
    final party = _partyController.text.trim();
    final now = DateTime.now();

    // ── NEW ────────────────────────────────────────────────────────
    if (_isNew) {
      final amount = _parsedAmount!;
      final debtId = const Uuid().v4();
      final today = DateTime(now.year, now.month, now.day);
      final debt = DebtRecord(
        id: debtId,
        tipe: _tipe,
        pihak: party,
        nominalAwal: amount,
        sisaNominal: amount,
        tanggalMulai: today,
        jatuhTempo: _dueDate,
        status: DebtStatus.belumLunas,
        catatan: note,
        updatedAt: now,
      );

      TransactionRecord? linked;
      if (_recordToBalance && _selectedAccountId != null) {
        final isHutang = _tipe == DebtType.hutang;
        linked = TransactionRecord(
          id: const Uuid().v4(),
          tanggal: now,
          tipe: isHutang ? TxType.pemasukan : TxType.pengeluaran,
          akunAsalId: isHutang ? null : _selectedAccountId,
          akunTujuanId: isHutang ? _selectedAccountId : null,
          nominal: amount,
          catatan: isHutang ? 'Loan from $party' : 'Loan to $party',
          updatedAt: now,
          hutangId: debtId,
        );
      }

      Navigator.of(
        context,
      ).pop(DebtFormResult(debt: debt, linkedTransaction: linked, isNew: true));
      return;
    }

    // ── EDIT ───────────────────────────────────────────────────────
    final existing = widget.existing!;
    final locked = _isAmountLocked(hasLinked);

    if (locked) {
      // Preserve nominalAwal + sisaNominal + status. Only metadata
      // (party / note / due date / tipe) changes.
      final updated = existing.copyWith(
        tipe: _tipe,
        pihak: party,
        jatuhTempo: _dueDate,
        clearJatuhTempo: _dueDate == null,
        catatan: note,
        updatedAt: now,
      );
      Navigator.of(context).pop(DebtFormResult(debt: updated));
      return;
    }

    // Free edit — either no linked tx, or new-ish debt.
    final amount = _parsedAmount!;
    final nextInitial = _hasPartialPayment ? existing.nominalAwal : amount;
    final nextRemaining = amount;

    final updated = existing.copyWith(
      tipe: _tipe,
      pihak: party,
      nominalAwal: nextInitial,
      sisaNominal: nextRemaining,
      jatuhTempo: _dueDate,
      clearJatuhTempo: _dueDate == null,
      catatan: note,
      updatedAt: now,
    );
    Navigator.of(context).pop(DebtFormResult(debt: updated));
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final provider = context.watch<FinanceProvider>();
    final activeAccounts = provider.activeAccounts;

    final hasLinked =
        widget.existing != null &&
        provider.transactions.any((t) => t.hutangId == widget.existing!.id);
    final amountLocked = _isAmountLocked(hasLinked);
    final canSubmit = _canSubmitWith(hasLinked);

    final ctaLabel = _isNew
        ? (_tipe == DebtType.hutang ? 'Add Debt' : 'Add Receivable')
        : 'Save Changes';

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
                  _isNew ? 'New Debt / Receivable' : 'Edit Details',
                  style: TextStyle(
                    color: palette.ink,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 18),

                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _PillChip(
                      label: 'Debt',
                      selected: _tipe == DebtType.hutang,
                      onTap: () => setState(() => _tipe = DebtType.hutang),
                    ),
                    _PillChip(
                      label: 'Receivable',
                      selected: _tipe == DebtType.piutang,
                      onTap: () => setState(() => _tipe = DebtType.piutang),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                const _MicroLabel('PARTY'),
                const SizedBox(height: 8),
                _SheetTextField(
                  controller: _partyController,
                  hint: 'Person or institution',
                  textCapitalization: TextCapitalization.words,
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 16),

                // ── Amount section ─────────────────────────────
                if (amountLocked)
                  _buildLockedAmount(palette)
                else
                  _buildEditableAmount(palette),
                const SizedBox(height: 16),

                const _MicroLabel('DUE DATE'),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _PillChip(
                      label: 'No due date',
                      selected: _dueDate == null,
                      onTap: () => setState(() => _dueDate = null),
                    ),
                    _PillChip(
                      label: '3 days',
                      selected: _isOffsetDays(3),
                      onTap: () => _setOffsetDays(3),
                    ),
                    _PillChip(
                      label: '7 days',
                      selected: _isOffsetDays(7),
                      onTap: () => _setOffsetDays(7),
                    ),
                    _PillChip(
                      label: '30 days',
                      selected: _isOffsetDays(30),
                      onTap: () => _setOffsetDays(30),
                    ),
                    _PillChip(
                      label: _isCustomDue
                          ? Dates.short(_dueDate!)
                          : 'Pick date',
                      selected: _isCustomDue,
                      onTap: _pickDate,
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                const _MicroLabel('NOTE (OPTIONAL)'),
                const SizedBox(height: 8),
                _SheetTextField(
                  controller: _noteController,
                  hint: 'e.g. Installment 2 of 3',
                  textCapitalization: TextCapitalization.sentences,
                ),
                const SizedBox(height: 16),

                if (_isNew && activeAccounts.isNotEmpty) ...[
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
                                _tipe == DebtType.hutang
                                    ? 'Creates a linked income transaction.'
                                    : 'Creates a linked expense transaction.',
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
                  if (_recordToBalance) ...[
                    const SizedBox(height: 12),
                    const _MicroLabel('ACCOUNT'),
                    const SizedBox(height: 8),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (var i = 0; i < activeAccounts.length; i++) ...[
                            _PillChip(
                              label: activeAccounts[i].nama,
                              selected:
                                  _selectedAccountId == activeAccounts[i].id,
                              onTap: () => setState(
                                () => _selectedAccountId = activeAccounts[i].id,
                              ),
                            ),
                            if (i != activeAccounts.length - 1)
                              const SizedBox(width: 8),
                          ],
                        ],
                      ),
                    ),
                  ],
                ] else if (_isNew && activeAccounts.isEmpty) ...[
                  Text(
                    'Create an account in Settings to record this against '
                    'a balance.',
                    style: TextStyle(
                      color: palette.inkMuted,
                      fontSize: 12,
                      height: 1.4,
                    ),
                  ),
                ],
                const SizedBox(height: 20),

                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton(
                    onPressed: canSubmit ? _submit : null,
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
                    child: Text(ctaLabel),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Amount section builders ─────────────────────────────────────

  Widget _buildEditableAmount(AppPalette palette) {
    final label = _hasPartialPayment ? 'REMAINING BALANCE' : 'PRINCIPAL AMOUNT';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _MicroLabel(label),
        if (_hasPartialPayment && widget.existing != null) ...[
          const SizedBox(height: 4),
          Text(
            'Original: ${Money.format(widget.existing!.nominalAwal)}',
            style: AppTypography.rowMeta.copyWith(
              color: palette.inkMuted,
              fontSize: 12,
            ),
          ),
        ],
        const SizedBox(height: 8),
        _SheetTextField(
          controller: _amountController,
          hint: '0',
          prefixText: Money.isIdr ? 'Rp ' : '\$ ',
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          onChanged: (_) => setState(() {}),
        ),
      ],
    );
  }

  Widget _buildLockedAmount(AppPalette palette) {
    final e = widget.existing!;
    final label = _isFullyPaid ? 'PAID IN FULL' : 'PRINCIPAL AMOUNT';
    final hint = _isFullyPaid
        ? 'This debt is settled — amounts are locked.'
        : 'Amount locked while linked transactions exist. '
              'Edit amounts via Record Payment, or delete the linked '
              'transactions first.';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _MicroLabel(label),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: palette.border),
            color: palette.inputBackground,
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  Money.format(e.nominalAwal),
                  style: TextStyle(
                    color: palette.ink,
                    fontSize: 16,
                    fontWeight: FontWeight.w500,
                    fontFeatures: const [FontFeature.tabularFigures()],
                  ),
                ),
              ),
              Text(
                'Locked',
                style: TextStyle(
                  color: palette.inkMuted,
                  fontSize: 11,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 6),
        Text(
          hint,
          style: TextStyle(
            color: palette.inkMuted,
            fontSize: 11.5,
            height: 1.4,
          ),
        ),
      ],
    );
  }
}

// ── Local helpers ────────────────────────────────────────────────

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
    this.textCapitalization = TextCapitalization.none,
    this.onChanged,
  });

  final TextEditingController controller;
  final String hint;
  final String? prefixText;
  final TextInputType? keyboardType;
  final TextCapitalization textCapitalization;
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
      textCapitalization: textCapitalization,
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
