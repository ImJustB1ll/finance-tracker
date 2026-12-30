import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../../app/formatters.dart';
import '../../../app/theme/app_theme.dart';
import '../../../app/theme/app_colors.dart';
import '../../../core/models/account_record.dart';
import '../../../core/models/category_record.dart';
import '../../../core/models/tx_record.dart';
import '../../../core/providers/finance_provider.dart';

/// Returned from the add/edit transaction sheet.
///
/// - [record] set when the user filled the form and tapped Save — the
///   caller is expected to persist it via `provider.saveTransaction`.
/// - [goToSettings] set when the sheet hit an empty-master-data guard
///   and the user tapped "Go to Settings" — the caller should navigate
///   to the Settings tab.
class AddTransactionResult {
  const AddTransactionResult({this.record, this.goToSettings = false});

  final TransactionRecord? record;
  final bool goToSettings;
}

Future<AddTransactionResult?> showAddTransactionSheet(
  BuildContext context, {
  TransactionRecord? existing,
}) {
  return showModalBottomSheet<AddTransactionResult>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.35),
    builder: (_) => _AddTransactionSheet(existing: existing),
  );
}

class _AddTransactionSheet extends StatefulWidget {
  const _AddTransactionSheet({this.existing});
  final TransactionRecord? existing;

  @override
  State<_AddTransactionSheet> createState() => _AddTransactionSheetState();
}

class _AddTransactionSheetState extends State<_AddTransactionSheet> {
  late final TextEditingController _titleController;
  late final TextEditingController _amountController;
  late TxType _type;
  late DateTime _date;
  String? _sourceId; // akun_asal_id (pengeluaran + transfer)
  String? _targetId; // akun_tujuan_id (pemasukan + transfer)
  String? _categoryId;
  String? _error;

  bool get _isNew => widget.existing == null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _titleController = TextEditingController(text: e?.catatan ?? '');
    _amountController = TextEditingController(
      text: e == null ? '' : _amountString(e.nominal),
    );
    _type = e?.tipe ?? TxType.pengeluaran;
    _date = e?.tanggal ?? DateTime.now();
    _sourceId = e?.akunAsalId;
    _targetId = e?.akunTujuanId;
    _categoryId = e?.kategoriId;
    _ensureDefaults();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _amountController.dispose();
    super.dispose();
  }

  String _amountString(double value) =>
      Money.isIdr ? value.toStringAsFixed(0) : value.toStringAsFixed(2);

  List<AccountRecord> _availableAccounts(FinanceProvider p) =>
      _isNew ? p.activeAccounts : p.accounts;

  /// Fills any missing account/category with sane defaults. Runs once on
  /// open and again on every type change. Safe no-op when accounts are
  /// empty (build() will show the empty-state guard instead).
  void _ensureDefaults() {
    final p = context.read<FinanceProvider>();
    final accounts = _availableAccounts(p);
    if (accounts.isEmpty) return;

    switch (_type) {
      case TxType.pengeluaran:
        if (_sourceId == null || !accounts.any((a) => a.id == _sourceId)) {
          _sourceId = accounts.first.id;
        }
        _targetId = null;
        final cats = p.categories
            .where((c) => c.tipe == CategoryType.pengeluaran)
            .toList();
        if (_categoryId == null || !cats.any((c) => c.id == _categoryId)) {
          _categoryId = cats.isNotEmpty ? cats.first.id : null;
        }
        break;

      case TxType.pemasukan:
        if (_targetId == null || !accounts.any((a) => a.id == _targetId)) {
          _targetId = accounts.first.id;
        }
        _sourceId = null;
        final cats = p.categories
            .where((c) => c.tipe == CategoryType.pemasukan)
            .toList();
        if (_categoryId == null || !cats.any((c) => c.id == _categoryId)) {
          _categoryId = cats.isNotEmpty ? cats.first.id : null;
        }
        break;

      case TxType.transfer:
        _categoryId = null;
        if (_sourceId == null || !accounts.any((a) => a.id == _sourceId)) {
          _sourceId = accounts.first.id;
        }
        if (_targetId == null || !accounts.any((a) => a.id == _targetId)) {
          final other = accounts.where((a) => a.id != _sourceId).toList();
          _targetId = other.isNotEmpty ? other.first.id : null;
        }
        break;
    }
  }

  void _setType(TxType type) {
    if (_type == type) return;
    setState(() {
      _type = type;
      _error = null;
      _ensureDefaults();
    });
  }

  Future<void> _pickDateTime() async {
    final date = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (date == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_date),
    );
    if (!mounted) return;

    final hour = time?.hour ?? _date.hour;
    final minute = time?.minute ?? _date.minute;
    setState(() {
      _date = DateTime(date.year, date.month, date.day, hour, minute);
    });
  }

  void _save() {
    final p = context.read<FinanceProvider>();
    final title = _titleController.text.trim();
    final amount = double.tryParse(
      _amountController.text.trim().replaceAll(',', ''),
    );

    if (title.isEmpty) {
      setState(() => _error = 'Please enter a title.');
      return;
    }
    if (amount == null || amount <= 0) {
      setState(() => _error = 'Please enter a valid amount.');
      return;
    }

    if (_type == TxType.pengeluaran) {
      if (_sourceId == null) {
        setState(() => _error = 'Select an account.');
        return;
      }
      if (_categoryId == null) {
        final hasAny = p.categories.any(
          (c) => c.tipe == CategoryType.pengeluaran,
        );
        setState(
          () => _error = hasAny
              ? 'Select a category.'
              : 'No expense categories yet — add them in Settings.',
        );
        return;
      }
    } else if (_type == TxType.pemasukan) {
      if (_targetId == null) {
        setState(() => _error = 'Select an account.');
        return;
      }
      if (_categoryId == null) {
        final hasAny = p.categories.any(
          (c) => c.tipe == CategoryType.pemasukan,
        );
        setState(
          () => _error = hasAny
              ? 'Select a category.'
              : 'No income categories yet — add them in Settings.',
        );
        return;
      }
    } else {
      // Transfer
      if (_sourceId == null) {
        setState(() => _error = 'Select a source account.');
        return;
      }
      if (_targetId == null) {
        setState(() => _error = 'Select a target account.');
        return;
      }
      if (_sourceId == _targetId) {
        setState(() => _error = 'Source and target must be different.');
        return;
      }
    }

    final record = TransactionRecord(
      id: widget.existing?.id ?? const Uuid().v4(),
      tanggal: _date,
      tipe: _type,
      kategoriId: _type == TxType.transfer ? null : _categoryId,
      akunAsalId: _type == TxType.pemasukan ? null : _sourceId,
      akunTujuanId: _type == TxType.pengeluaran ? null : _targetId,
      nominal: amount,
      catatan: title,
      updatedAt: DateTime.now(),
    );

    Navigator.of(context).pop(AddTransactionResult(record: record));
  }

  String _formatDateTime(DateTime dt) =>
      '${Dates.short(dt)} · ${Dates.time(dt)}';

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final p = context.watch<FinanceProvider>();
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    if (p.accounts.isEmpty) {
      return _buildEmptyState(palette, bottomInset);
    }

    final accounts = _availableAccounts(p);
    final expenseCats = p.categories
        .where((c) => c.tipe == CategoryType.pengeluaran)
        .toList();
    final incomeCats = p.categories
        .where((c) => c.tipe == CategoryType.pemasukan)
        .toList();

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(const Duration(days: 1));
    final currentDay = DateTime(_date.year, _date.month, _date.day);
    final isToday = currentDay == today;
    final isYesterday = currentDay == yesterday;

    final canTransfer = accounts.length >= 2;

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
                  _isNew ? 'New Transaction' : 'Edit Transaction',
                  style: TextStyle(
                    color: palette.ink,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 18),

                // ── Type pills ─────────────────────────────
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _PillChip(
                      label: 'Expense',
                      selected: _type == TxType.pengeluaran,
                      onTap: () => _setType(TxType.pengeluaran),
                    ),
                    _PillChip(
                      label: 'Income',
                      selected: _type == TxType.pemasukan,
                      onTap: () => _setType(TxType.pemasukan),
                    ),
                    if (canTransfer)
                      _PillChip(
                        label: 'Transfer',
                        selected: _type == TxType.transfer,
                        onTap: () => _setType(TxType.transfer),
                      ),
                  ],
                ),
                const SizedBox(height: 20),

                // ── Amount ─────────────────────────────────
                const _MicroLabel('AMOUNT'),
                const SizedBox(height: 8),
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

                // ── Title (maps to catatan) ────────────────
                const _MicroLabel('TITLE'),
                const SizedBox(height: 8),
                _SheetTextField(
                  controller: _titleController,
                  hint: 'e.g. Coffee Shop',
                  textCapitalization: TextCapitalization.words,
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 16),

                // ── Category (expense / income only) ───────
                if (_type != TxType.transfer) ...[
                  const _MicroLabel('CATEGORY'),
                  const SizedBox(height: 8),
                  _buildCategoryPicker(
                    palette,
                    _type == TxType.pemasukan ? incomeCats : expenseCats,
                  ),
                  const SizedBox(height: 16),
                ],

                // ── Source account ─────────────────────────
                if (_type != TxType.pemasukan) ...[
                  _MicroLabel(
                    _type == TxType.transfer ? 'FROM ACCOUNT' : 'ACCOUNT',
                  ),
                  const SizedBox(height: 8),
                  _buildAccountPicker(
                    palette,
                    accounts,
                    _sourceId,
                    (id) => setState(() {
                      _sourceId = id;
                      // If source == target on transfer, swap target.
                      if (_type == TxType.transfer && _targetId == id) {
                        final other = accounts
                            .where((a) => a.id != id)
                            .toList();
                        _targetId = other.isNotEmpty ? other.first.id : null;
                      }
                    }),
                  ),
                  const SizedBox(height: 16),
                ],

                // ── Target account ─────────────────────────
                if (_type != TxType.pengeluaran) ...[
                  _MicroLabel(
                    _type == TxType.transfer ? 'TO ACCOUNT' : 'ACCOUNT',
                  ),
                  const SizedBox(height: 8),
                  _buildAccountPicker(
                    palette,
                    accounts,
                    _targetId,
                    (id) => setState(() {
                      _targetId = id;
                      if (_type == TxType.transfer && _sourceId == id) {
                        final other = accounts
                            .where((a) => a.id != id)
                            .toList();
                        _sourceId = other.isNotEmpty ? other.first.id : null;
                      }
                    }),
                  ),
                  const SizedBox(height: 16),
                ],

                // ── Date & time ────────────────────────────
                const _MicroLabel('DATE & TIME'),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _PillChip(
                      label: 'Today',
                      selected: isToday,
                      onTap: () => setState(() {
                        _date = DateTime(
                          today.year,
                          today.month,
                          today.day,
                          now.hour,
                          now.minute,
                        );
                      }),
                    ),
                    _PillChip(
                      label: 'Yesterday',
                      selected: isYesterday,
                      onTap: () => setState(() {
                        _date = DateTime(
                          yesterday.year,
                          yesterday.month,
                          yesterday.day,
                          now.hour,
                          now.minute,
                        );
                      }),
                    ),
                    _PillChip(
                      label: isToday || isYesterday
                          ? 'Pick date…'
                          : _formatDateTime(_date),
                      selected: !isToday && !isYesterday,
                      onTap: _pickDateTime,
                    ),
                  ],
                ),

                // ── Error banner ───────────────────────────
                if (_error != null) ...[
                  const SizedBox(height: 16),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: palette.expense.withValues(alpha: 0.10),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      _error!,
                      style: TextStyle(
                        color: palette.expense,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ],

                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton(
                    onPressed: _save,
                    style: FilledButton.styleFrom(
                      backgroundColor: palette.ctaBackground,
                      foregroundColor: palette.ctaForeground,
                      elevation: 0,
                      shape: const StadiumBorder(),
                      textStyle: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    child: Text(_isNew ? 'Save Transaction' : 'Save Changes'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Empty-master-data guard ───────────────────────────────────

  Widget _buildEmptyState(AppPalette palette, double bottomInset) {
    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: Container(
        decoration: BoxDecoration(
          color: palette.sheetBackground,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                _CloseButton(onTap: () => Navigator.of(context).pop()),
                const SizedBox(height: 18),
                Text(
                  'No accounts yet',
                  style: TextStyle(
                    color: palette.ink,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  'You need at least one account before recording '
                  'transactions. Create one in Settings.',
                  style: TextStyle(
                    color: palette.inkMuted,
                    fontSize: 14,
                    height: 1.45,
                  ),
                ),
                const SizedBox(height: 24),
                SizedBox(
                  width: double.infinity,
                  height: 52,
                  child: FilledButton(
                    onPressed: () => Navigator.of(context)
                        .pop(const AddTransactionResult(goToSettings: true)),
                    style: FilledButton.styleFrom(
                      backgroundColor: palette.ctaBackground,
                      foregroundColor: palette.ctaForeground,
                      elevation: 0,
                      shape: const StadiumBorder(),
                      textStyle: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    child: const Text('Go to Settings'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // ── Pickers ────────────────────────────────────────────────────

  Widget _buildCategoryPicker(
    AppPalette palette,
    List<CategoryRecord> categories,
  ) {
    if (categories.isEmpty) {
      return Text(
        'No categories yet — add them in Settings.',
        style: TextStyle(color: palette.inkMuted, fontSize: 13),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var i = 0; i < categories.length; i++) ...[
            _PillChip(
              label: categories[i].nama,
              selected: _categoryId == categories[i].id,
              onTap: () => setState(() {
                _categoryId = categories[i].id;
                _error = null;
              }),
            ),
            if (i != categories.length - 1) const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }

  Widget _buildAccountPicker(
    AppPalette palette,
    List<AccountRecord> accounts,
    String? selectedId,
    ValueChanged<String?> onSelect,
  ) {
    if (accounts.isEmpty) {
      return Text(
        'No accounts available.',
        style: TextStyle(color: palette.inkMuted, fontSize: 13),
      );
    }

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          for (var i = 0; i < accounts.length; i++) ...[
            _PillChip(
              label: accounts[i].isActive
                  ? accounts[i].nama
                  : '${accounts[i].nama} (archived)',
              selected: selectedId == accounts[i].id,
              onTap: () => onSelect(accounts[i].id),
            ),
            if (i != accounts.length - 1) const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }
}

// ── Shared sheet controls ────────────────────────────────────────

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
