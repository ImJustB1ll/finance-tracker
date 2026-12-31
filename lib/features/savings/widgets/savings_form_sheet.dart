import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../../../app/formatters.dart';
import '../../../app/theme/app_theme.dart';
import '../../../core/models/account_record.dart';
import '../../../core/models/savings_meta_record.dart';

/// Result of [showSavingsFormSheet] — always returns BOTH records so
/// the caller persists via `provider.saveAccount(...)` and
/// `provider.saveSavingsMeta(...)`. On edit, `account.id` and
/// `meta.id` are preserved (only fields change).
class SavingsFormResult {
  const SavingsFormResult({
    required this.account,
    required this.meta,
    this.isNew = false,
  });

  final AccountRecord account;
  final SavingsMetaRecord meta;
  final bool isNew;
}

Future<SavingsFormResult?> showSavingsFormSheet(
  BuildContext context, {
  AccountRecord? existingAccount,
  SavingsMetaRecord? existingMeta,
}) {
  return showModalBottomSheet<SavingsFormResult>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.35),
    builder: (_) => _SavingsFormSheet(
      existingAccount: existingAccount,
      existingMeta: existingMeta,
    ),
  );
}

class _SavingsFormSheet extends StatefulWidget {
  const _SavingsFormSheet({this.existingAccount, this.existingMeta});

  final AccountRecord? existingAccount;
  final SavingsMetaRecord? existingMeta;

  @override
  State<_SavingsFormSheet> createState() => _SavingsFormSheetState();
}

class _SavingsFormSheetState extends State<_SavingsFormSheet> {
  static const List<String> _hexColors = [
    '#5B6CFF', // catIndigo
    '#9E77ED', // catPurple
    '#2ED3B7', // catTeal
    '#FDB022', // catAmber
    '#F670C7', // catPink
    '#98A2B3', // catGray
  ];

  late final TextEditingController _nameController;
  late final TextEditingController _balanceController;
  late final TextEditingController _targetController;
  late final TextEditingController _noteController;
  late AccountType _type;
  late String _hexColor;

  bool get _isNew => widget.existingAccount == null;

  @override
  void initState() {
    super.initState();
    final acc = widget.existingAccount;
    final meta = widget.existingMeta;

    _nameController = TextEditingController(text: acc?.nama ?? '');
    _balanceController = TextEditingController(
      text: acc == null ? '' : _amountString(acc.saldoAwal),
    );
    _targetController = TextEditingController(
      text: (meta == null || !meta.hasTarget)
          ? ''
          : _amountString(meta.nominalTarget!),
    );
    _noteController = TextEditingController(text: meta?.catatan ?? '');
    _type = acc?.tipe ?? AccountType.bank;
    _hexColor = meta?.warnaHex ?? _hexColors.first;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _balanceController.dispose();
    _targetController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  String _amountString(double value) =>
      Money.isIdr ? value.toStringAsFixed(0) : value.toStringAsFixed(2);

  double? _parseAmount(String raw) {
    final trimmed = raw.trim().replaceAll(',', '');
    if (trimmed.isEmpty) return null;
    return double.tryParse(trimmed);
  }

  bool get _canSubmit {
    if (_nameController.text.trim().isEmpty) return false;
    final balance = _parseAmount(_balanceController.text) ?? 0;
    if (balance < 0) return false;
    final targetRaw = _targetController.text.trim();
    if (targetRaw.isNotEmpty) {
      final target = _parseAmount(targetRaw);
      if (target == null || target <= 0) return false;
    }
    return true;
  }

  void _submit() {
    if (!_canSubmit) return;

    final nama = _nameController.text.trim();
    final balance = _parseAmount(_balanceController.text) ?? 0;
    final targetRaw = _targetController.text.trim();
    final target = targetRaw.isEmpty ? null : _parseAmount(targetRaw);
    final note = _noteController.text.trim();
    final now = DateTime.now();

    if (_isNew) {
      final accountId = const Uuid().v4();
      final account = AccountRecord(
        id: accountId,
        nama: nama,
        tipe: _type,
        saldoAwal: balance,
      );
      final meta = SavingsMetaRecord(
        id: const Uuid().v4(),
        akunId: accountId,
        nominalTarget: target,
        warnaHex: _hexColor,
        catatan: note,
        updatedAt: now,
      );
      Navigator.of(context)
          .pop(SavingsFormResult(account: account, meta: meta, isNew: true));
      return;
    }

    final existingAcc = widget.existingAccount!;
    final existingMeta = widget.existingMeta!;

    final account = existingAcc.copyWith(
      nama: nama,
      tipe: _type,
      saldoAwal: balance,
    );
    final meta = existingMeta.copyWith(
      nominalTarget: target,
      clearNominalTarget: target == null,
      warnaHex: _hexColor,
      catatan: note,
      updatedAt: now,
    );

    Navigator.of(context).pop(SavingsFormResult(account: account, meta: meta));
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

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
                  _isNew ? 'New Savings Account' : 'Edit Savings Account',
                  style: TextStyle(
                    color: palette.ink,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 18),

                const _MicroLabel('ACCOUNT NAME'),
                const SizedBox(height: 8),
                _SheetTextField(
                  controller: _nameController,
                  hint: 'e.g. BCA Tabungan, GoPay, Cash',
                  textCapitalization: TextCapitalization.words,
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 16),

                const _MicroLabel('PLATFORM TYPE'),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _PillChip(
                      label: 'Bank',
                      selected: _type == AccountType.bank,
                      onTap: () => setState(() => _type = AccountType.bank),
                    ),
                    _PillChip(
                      label: 'E-Wallet',
                      selected: _type == AccountType.eWallet,
                      onTap: () => setState(() => _type = AccountType.eWallet),
                    ),
                    _PillChip(
                      label: 'Cash',
                      selected: _type == AccountType.tunai,
                      onTap: () => setState(() => _type = AccountType.tunai),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                const _MicroLabel('OPENING BALANCE'),
                const SizedBox(height: 8),
                _SheetTextField(
                  controller: _balanceController,
                  hint: '0',
                  prefixText: Money.isIdr ? 'Rp ' : '\$ ',
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 16),

                const _MicroLabel('TARGET AMOUNT (OPTIONAL)'),
                const SizedBox(height: 8),
                _SheetTextField(
                  controller: _targetController,
                  hint: 'Leave empty for no target',
                  prefixText: Money.isIdr ? 'Rp ' : '\$ ',
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 16),

                const _MicroLabel('COLOR'),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 4,
                  runSpacing: 4,
                  children: [
                    for (final hex in _hexColors)
                      _ColorSwatch(
                        hex: hex,
                        selected: _hexColor == hex,
                        onTap: () => setState(() => _hexColor = hex),
                      ),
                  ],
                ),
                const SizedBox(height: 16),

                const _MicroLabel('NOTE (OPTIONAL)'),
                const SizedBox(height: 8),
                _SheetTextField(
                  controller: _noteController,
                  hint: 'e.g. Main savings',
                  textCapitalization: TextCapitalization.sentences,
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
                    child: Text(_isNew ? 'Create Account' : 'Save Changes'),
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
            ),
          ),
        ),
      ),
    );
  }
}

class _ColorSwatch extends StatelessWidget {
  const _ColorSwatch({
    required this.hex,
    required this.selected,
    required this.onTap,
  });

  final String hex;
  final bool selected;
  final VoidCallback onTap;

  Color _parse() {
    final h = hex.replaceFirst('#', '');
    if (h.length == 6) {
      final v = int.tryParse(h, radix: 16);
      if (v != null) return Color(0xFF000000 | v);
    }
    return const Color(0xFF98A2B3);
  }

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
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: _parse(),
                shape: BoxShape.circle,
                border: Border.all(
                  color: selected ? palette.ink : Colors.transparent,
                  width: 2,
                ),
              ),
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
