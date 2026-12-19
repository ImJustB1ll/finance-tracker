import 'package:material_ui/material_ui.dart';
import 'package:uuid/uuid.dart';

import '../../../app/formatters.dart';
import '../../../app/theme/app_theme.dart';
import '../models/savings_goal.dart';

class SavingsFormResult {
  const SavingsFormResult({
    required this.item,
    required this.isNew,
  });

  final SavingsGoal item;
  final bool isNew;
}

Future<SavingsFormResult?> showSavingsFormSheet(
  BuildContext context, {
  SavingsGoal? existing,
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

  final SavingsGoal? existing;

  @override
  State<_SavingsFormSheet> createState() => _SavingsFormSheetState();
}

class _SavingsFormSheetState extends State<_SavingsFormSheet> {
  static const List<Color> _palette = [
    Color(0xFFE8506E),
    Color(0xFFFFB84D),
    Color(0xFFFF8A5B),
    Color(0xFFF2545B),
    Color(0xFF9E77ED),
  ];

  late final TextEditingController _nameController;
  late final TextEditingController _targetController;
  late final TextEditingController _startController;
  late final TextEditingController _noteController;

  late Color _color;
  DateTime? _targetDate;

  bool get _isNew => widget.existing == null;

  @override
  void initState() {
    super.initState();
    final e = widget.existing;
    _nameController = TextEditingController(text: e?.name ?? '');
    _targetController = TextEditingController(
      text: e == null ? '' : _amountString(e.targetAmount),
    );
    _startController = TextEditingController();
    _noteController = TextEditingController(text: e?.note ?? '');
    _color = e?.color ?? _palette.first;
    _targetDate = e?.targetDate;
  }

  @override
  void dispose() {
    _nameController.dispose();
    _targetController.dispose();
    _startController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  String _amountString(double value) {
    return Money.isIdr ? value.toStringAsFixed(0) : value.toStringAsFixed(2);
  }

  double? _parse(String raw) =>
      double.tryParse(raw.trim().replaceAll(',', ''));

  double? get _parsedTarget => _parse(_targetController.text);

  double get _parsedStart => _parse(_startController.text) ?? 0;

  bool get _canSubmit {
    final name = _nameController.text.trim();
    final target = _parsedTarget ?? 0;
    if (name.isEmpty || target <= 0) return false;
    if (_isNew && _parsedStart < 0) return false;
    return true;
  }

  DateTime _addMonths(DateTime base, int months) {
    return DateTime(base.year, base.month + months, base.day);
  }

  bool _isOffsetMonths(int months) {
    if (_targetDate == null) return false;
    final now = DateTime.now();
    final target = _addMonths(DateTime(now.year, now.month, now.day), months);
    final d = _targetDate!;
    return d.year == target.year && d.month == target.month && d.day == target.day;
  }

  bool get _isCustomDate {
    if (_targetDate == null) return false;
    return !_isOffsetMonths(3) && !_isOffsetMonths(6) && !_isOffsetMonths(12);
  }

  void _setOffsetMonths(int months) {
    final now = DateTime.now();
    final base = DateTime(now.year, now.month, now.day);
    setState(() => _targetDate = _addMonths(base, months));
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final initial = _targetDate ?? _addMonths(now, 6);
    final picked = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 10),
    );
    if (picked != null) {
      setState(() => _targetDate = DateTime(picked.year, picked.month, picked.day));
    }
  }

  void _submit() {
    if (!_canSubmit) return;

    final name = _nameController.text.trim();
    final target = _parsedTarget!;
    final note = _noteController.text.trim();
    final now = DateTime.now();

    if (_isNew) {
      final start = _parsedStart;
      final item = SavingsGoal(
        id: const Uuid().v4(),
        name: name,
        targetAmount: target,
        currentAmount: start,
        color: _color,
        targetDate: _targetDate,
        note: note,
        updatedAt: now,
        contributions: start > 0
            ? [
                SavingsContribution(
                  id: const Uuid().v4(),
                  amount: start,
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
      targetAmount: target,
      color: _color,
      targetDate: _targetDate,
      clearTargetDate: _targetDate == null,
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
                  _isNew ? 'New Savings Goal' : 'Edit Goal',
                  style: TextStyle(
                    color: palette.ink,
                    fontSize: 24,
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 18),

                const _MicroLabel('GOAL NAME'),
                const SizedBox(height: 8),
                _SheetTextField(
                  controller: _nameController,
                  hint: 'e.g. Emergency Fund',
                  textCapitalization: TextCapitalization.words,
                  onChanged: (_) => setState(() {}),
                ),
                const SizedBox(height: 16),

                const _MicroLabel('TARGET AMOUNT'),
                const SizedBox(height: 8),
                _SheetTextField(
                  controller: _targetController,
                  hint: '0',
                  prefixText: Money.isIdr ? 'Rp ' : '\$ ',
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  onChanged: (_) => setState(() {}),
                ),

                if (_isNew) ...[
                  const SizedBox(height: 16),
                  const _MicroLabel('STARTING AMOUNT (OPTIONAL)'),
                  const SizedBox(height: 8),
                  _SheetTextField(
                    controller: _startController,
                    hint: '0',
                    prefixText: Money.isIdr ? 'Rp ' : '\$ ',
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    onChanged: (_) => setState(() {}),
                  ),
                ] else ...[
                  const SizedBox(height: 8),
                  Text(
                    'Current saved: ${Money.format(widget.existing!.currentAmount)}',
                    style: AppTypography.rowMeta.copyWith(
                      color: palette.inkMuted,
                      fontSize: 12,
                    ),
                  ),
                ],

                const SizedBox(height: 16),
                const _MicroLabel('TARGET DATE'),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _PillChip(
                      label: 'No deadline',
                      selected: _targetDate == null,
                      onTap: () => setState(() => _targetDate = null),
                    ),
                    _PillChip(
                      label: '3 months',
                      selected: _isOffsetMonths(3),
                      onTap: () => _setOffsetMonths(3),
                    ),
                    _PillChip(
                      label: '6 months',
                      selected: _isOffsetMonths(6),
                      onTap: () => _setOffsetMonths(6),
                    ),
                    _PillChip(
                      label: '1 year',
                      selected: _isOffsetMonths(12),
                      onTap: () => _setOffsetMonths(12),
                    ),
                    _PillChip(
                      label: _isCustomDate
                          ? Dates.short(_targetDate!)
                          : 'Pick date',
                      selected: _isCustomDate,
                      onTap: _pickDate,
                    ),
                  ],
                ),
                const SizedBox(height: 16),

                const _MicroLabel('COLOR'),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 4,
                  runSpacing: 4,
                  children: [
                    for (final color in _palette)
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
                  hint: 'e.g. Year-end trip',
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
                    child: Text(_isNew ? 'Create Goal' : 'Save Changes'),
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