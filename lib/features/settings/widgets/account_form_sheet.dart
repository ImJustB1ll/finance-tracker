import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../../../app/formatters.dart';
import '../../../app/theme/app_theme.dart';
import '../models/master_data.dart';

class AccountFormResult {
  const AccountFormResult({
    this.item,
    this.isNew = false,
    this.removeRequested = false,
  });

  final MasterAccount? item;
  final bool isNew;
  final bool removeRequested;
}

Future<AccountFormResult?> showAccountFormSheet(
  BuildContext context, {
  MasterAccount? existing,
}) {
  return showModalBottomSheet<AccountFormResult>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.35),
    builder: (_) => _AccountFormSheet(existing: existing),
  );
}

class _AccountFormSheet extends StatefulWidget {
  const _AccountFormSheet({this.existing});

  final MasterAccount? existing;

  @override
  State<_AccountFormSheet> createState() => _AccountFormSheetState();
}

class _AccountFormSheetState extends State<_AccountFormSheet> {
  late final TextEditingController _nameController;
  late final TextEditingController _balanceController;
  late MasterAccountType _type;

  bool get _isNew => widget.existing == null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _nameController = TextEditingController(text: e?.name ?? '');
    _balanceController = TextEditingController(
      text: e == null ? '' : _amountString(e.openingBalance),
    );
    _type = e?.type ?? MasterAccountType.bank;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _balanceController.dispose();
    super.dispose();
  }

  String _amountString(double value) =>
      Money.isIdr ? value.toStringAsFixed(0) : value.toStringAsFixed(2);

  double? get _parsedBalance {
    final raw = _balanceController.text.trim();
    if (raw.isEmpty) return 0;
    return double.tryParse(raw.replaceAll(',', ''));
  }

  bool get _canSubmit {
    if (_nameController.text.trim().isEmpty) return false;
    final b = _parsedBalance;
    return b != null && b >= 0;
  }

  void _submit() {
    if (!_canSubmit) return;

    final name = _nameController.text.trim();
    final balance = _parsedBalance ?? 0;
    final now = DateTime.now();

    if (_isNew) {
      final item = MasterAccount(
        id: const Uuid().v4(),
        name: name,
        type: _type,
        openingBalance: balance,
        updatedAt: now,
      );
      Navigator.of(context).pop(AccountFormResult(item: item, isNew: true));
      return;
    }

    final updated = widget.existing!.copyWith(
      name: name,
      type: _type,
      openingBalance: balance,
      updatedAt: now,
    );
    Navigator.of(context).pop(AccountFormResult(item: updated));
  }

  Future<void> _confirmRemove() async {
    final palette = context.palette;
    final name = widget.existing?.name ?? '';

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
          '$name will be removed. In the real backend, accounts referenced '
          'by transactions are archived instead of deleted.',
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
      Navigator.of(context).pop(const AccountFormResult(removeRequested: true));
    }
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
                  _isNew ? 'New Account' : 'Edit Account',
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
                  hint: 'e.g. BCA, GoPay, Dompet Tunai',
                  textCapitalization: TextCapitalization.words,
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 16),

                const _MicroLabel('ACCOUNT TYPE'),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _PillChip(
                      label: 'Cash',
                      selected: _type == MasterAccountType.cash,
                      onTap: () =>
                          setState(() => _type = MasterAccountType.cash),
                    ),
                    _PillChip(
                      label: 'Bank',
                      selected: _type == MasterAccountType.bank,
                      onTap: () =>
                          setState(() => _type = MasterAccountType.bank),
                    ),
                    _PillChip(
                      label: 'E-Wallet',
                      selected: _type == MasterAccountType.eWallet,
                      onTap: () =>
                          setState(() => _type = MasterAccountType.eWallet),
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
                    child: Text(_isNew ? 'Add Account' : 'Save Changes'),
                  ),
                ),

                if (!_isNew) ...[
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
