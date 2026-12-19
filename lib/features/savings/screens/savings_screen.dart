import 'package:flutter/services.dart' show HapticFeedback;
import 'package:material_ui/material_ui.dart';

import '../../../app/formatters.dart';
import '../../../app/theme/app_theme.dart';
import '../models/savings_goal.dart';
import '../widgets/savings_contribution_sheet.dart';
import '../widgets/savings_form_sheet.dart';
import '../widgets/savings_goal_row.dart';

enum _SavingsFilter { all, active, completed }

extension on _SavingsFilter {
  String get label {
    switch (this) {
      case _SavingsFilter.all:
        return 'All';
      case _SavingsFilter.active:
        return 'Active';
      case _SavingsFilter.completed:
        return 'Completed';
    }
  }
}

class SavingsScreen extends StatefulWidget {
  const SavingsScreen({
    super.key,
    required this.savingsGoals,
    required this.onSavingsChanged,
    required this.isBalanceVisible,
  });

  final List<SavingsGoal> savingsGoals;
  final ValueChanged<List<SavingsGoal>> onSavingsChanged;
  final bool isBalanceVisible;

  @override
  State<SavingsScreen> createState() => _SavingsScreenState();
}

class _SavingsScreenState extends State<SavingsScreen> {
  _SavingsFilter _filter = _SavingsFilter.all;

  double get _totalSaved => widget.savingsGoals
      .fold<double>(0, (sum, goal) => sum + goal.currentAmount);

  int get _completedCount =>
      widget.savingsGoals.where((goal) => goal.isCompleted).length;

  List<SavingsGoal> get _filtered {
    final list = widget.savingsGoals.where((goal) {
      switch (_filter) {
        case _SavingsFilter.all:
          return true;
        case _SavingsFilter.active:
          return !goal.isCompleted;
        case _SavingsFilter.completed:
          return goal.isCompleted;
      }
    }).toList();

    if (_filter == _SavingsFilter.completed) {
      list.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    } else {
      list.sort((a, b) {
        if (a.isCompleted && !b.isCompleted) return 1;
        if (!a.isCompleted && b.isCompleted) return -1;
        if (a.targetDate == null && b.targetDate == null) return 0;
        if (a.targetDate == null) return 1;
        if (b.targetDate == null) return -1;
        return a.targetDate!.compareTo(b.targetDate!);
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

  Future<void> _openForm({SavingsGoal? existing}) async {
    final result = await showSavingsFormSheet(context, existing: existing);
    if (!mounted || result == null) return;

    final updated = [...widget.savingsGoals];
    final index = updated.indexWhere((g) => g.id == result.item.id);
    if (index >= 0) {
      updated[index] = result.item;
    } else {
      updated.insert(0, result.item);
    }
    widget.onSavingsChanged(updated);

    _showMessage(result.isNew ? 'Savings goal created.' : 'Savings goal updated.');
  }

  Future<void> _openContribution(SavingsGoal goal) async {
    final result = await showSavingsContributionSheet(
      context,
      goal: goal,
      isBalanceVisible: widget.isBalanceVisible,
    );
    if (!mounted || result == null) return;

    if (result.editRequested) {
      await _openForm(existing: goal);
      return;
    }

    final updatedGoal = result.updatedGoal;
    if (updatedGoal == null) return;

    final updated = [...widget.savingsGoals];
    final index = updated.indexWhere((g) => g.id == updatedGoal.id);
    if (index >= 0) updated[index] = updatedGoal;
    widget.onSavingsChanged(updated);

    final linked = result.recordToBalance
        ? ' Linked transfer added.'
        : '';

    if (updatedGoal.isCompleted) {
      _showMessage('Goal reached · ${updatedGoal.name} completed.$linked');
    } else {
      _showMessage(
        'Contribution recorded · '
        '${Money.format(updatedGoal.remainingAmount)} to go.$linked',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final items = _filtered;
    final totalCount = widget.savingsGoals.length;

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
                    'Savings',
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
                    label: 'Total saved',
                    value: widget.isBalanceVisible
                        ? Money.format(_totalSaved)
                        : '••••••',
                  ),
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: _SummaryMetric(
                    label: 'Goals completed',
                    value: '$_completedCount of $totalCount',
                  ),
                ),
              ],
            ),
            const SizedBox(height: 22),

            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final filter in _SavingsFilter.values) ...[
                    _FilterPill(
                      label: filter.label,
                      selected: _filter == filter,
                      onTap: () {
                        HapticFeedback.selectionClick();
                        setState(() => _filter = filter);
                      },
                    ),
                    if (filter != _SavingsFilter.values.last)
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
                        _filter == _SavingsFilter.completed
                            ? 'No completed goals yet'
                            : 'No savings goals yet',
                        style: TextStyle(
                          color: palette.inkMuted,
                          fontSize: 14,
                        ),
                      ),
                      if (_filter != _SavingsFilter.completed) ...[
                        const SizedBox(height: 12),
                        OutlinedButton(
                          onPressed: () => _openForm(),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: palette.ink,
                            side: BorderSide(color: palette.border),
                            minimumSize: const Size(44, 44),
                            shape: const StadiumBorder(),
                          ),
                          child: const Text('Add Savings Goal'),
                        ),
                      ],
                    ],
                  ),
                ),
              )
            else
              for (var i = 0; i < items.length; i++) ...[
                SavingsGoalRow(
                  goal: items[i],
                  isBalanceVisible: widget.isBalanceVisible,
                  onTap: () => _openContribution(items[i]),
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
  const _SummaryMetric({required this.label, required this.value});

  final String label;
  final String value;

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
            value,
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