import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../../../app/formatters.dart';
import '../../../app/theme/app_theme.dart';
import '../models/savings_account.dart';

class SavingsFormResult {
  const SavingsFormResult({required this.item, required this.isNew});

  final SavingsAccount item;
  final bool isNew;
}

Future<SavingsFormResult?> showSavingsFormSheet(
  BuildContext context, {
  SavingsAccount? existing,
}) {
  return showModalBottomSheet<SavingsFormResult>(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    barrierColor: Colors.black.withValues(alpha: 0.35),
    builder: (_) => _SavingsFormSheet(existing: existing),
  );
}

class _SavingsFormSheet extends StatefulWidget {
  const _SavingsFormSheet({this.existing});

  final SavingsAccount? existing;

  @override
  State<_SavingsFormSheet> createState() => _SavingsFormSheetState();
}

class _SavingsFormSheetState extends State<_SavingsFormSheet> {
  static const List<Color> _colors = [
    Color(0xFF2F3E9E),
    Color(0xFF0E7490),
    Color(0xFF6D28D9),
    Color(0xFF475569),
    Color(0xFFB45309),
  ];

  late final TextEditingController _nameController;
  late final TextEditingController _balanceController;
  late final TextEditingController _targetController;
  late final TextEditingController _noteController;

  late SavingsPlatformType _platformType;
  late Color _color;

  bool get _isNew => widget.existing == null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _nameController = TextEditingController(text: e?.name ?? '');
    _balanceController = TextEditingController(
      text: e == null ? '' : _amountString(e.balance),
    );
    _targetController = TextEditingController(
      text: (e == null || !e.hasTarget) ? '' : _amountString(e.targetAmount!),
    );
    _noteController = TextEditingController(text: e?.note ?? '');
    _platformType = e?.platformType ?? SavingsPlatformType.bank;
    _color = e?.color ?? _colors.first;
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

  double? _parse(String raw) => double.tryParse(raw.trim().replaceAll(',', ''));

  double? get _parsedBalance {
    final raw = _balanceController.text.trim();
    if (raw.isEmpty) return 0;
    return _parse(raw);
  }

  double? get _parsedTarget {
    final raw = _targetController.text.trim();
    if (raw.isEmpty) return null;
    return _parse(raw);
  }

  bool get _canSubmit {
    if (_nameController.text.trim().isEmpty) return false;
    final b = _parsedBalance;
    if (b == null || b < 0) return false;
    final rawTarget = _targetController.text.trim();
    if (rawTarget.isNotEmpty) {
      final t = _parsedTarget;
      if (t == null || t <= 0) return false;
    }
    return true;
  }

  void _submit() {
    if (!_canSubmit) return;

    final name = _nameController.text.trim();
    final balance = _parsedBalance ?? 0;
    final rawTarget = _targetController.text.trim();
    final target = rawTarget.isEmpty ? null : _parsedTarget;
    final note = _noteController.text.trim();
    final now = DateTime.now();

    if (_isNew) {
      final item = SavingsAccount(
        id: const Uuid().v4(),
        name: name,
        platformType: _platformType,
        balance: balance,
        targetAmount: target,
        color: _color,
        note: note,
        updatedAt: now,
        activity: balance > 0
            ? [
                SavingsActivity(
                  id: const Uuid().v4(),
                  amount: balance,
                  date: now,
                  note: 'Starting balance',
                ),
              ]
            : const [],
      );
      Navigator.of(context).pop(SavingsFormResult(item: item, isNew: true));
      return;
    }

    final existing = widget.existing!;
    final updated = existing.copyWith(
      name: name,
      platformType: _platformType,
      balance: balance,
      targetAmount: target,
      clearTarget: target == null,
      color: _color,
      note: note,
      updatedAt: now,
    );

    Navigator.of(context).pop(SavingsFormResult(item: updated, isNew: false));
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
                  _isNew ? 'New Savings Account' : 'Edit Account',
                  style: TextStyle(
                    color: palette.ink,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 18),

                const _MicroLabel('PLATFORM NAME'),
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
                      selected: _platformType == SavingsPlatformType.bank,
                      onTap: () => setState(
                        () => _platformType = SavingsPlatformType.bank,
                      ),
                    ),
                    _PillChip(
                      label: 'E-Wallet',
                      selected: _platformType == SavingsPlatformType.eWallet,
                      onTap: () => setState(
                        () => _platformType = SavingsPlatformType.eWallet,
                      ),
                    ),
                    _PillChip(
                      label: 'Cash',
                      selected: _platformType == SavingsPlatformType.cash,
                      onTap: () => setState(
                        () => _platformType = SavingsPlatformType.cash,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                const _MicroLabel('CURRENT BALANCE'),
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
                    for (final color in _colors)
                      _ColorSwatch(
                        color: color,
                        selected: _color == color,
                        onTap: () => setState(() => _color = color),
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

class _ColorSwatch extends StatelessWidget {
  const _ColorSwatch({
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final Color color;
  final bool selected;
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
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: color,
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
