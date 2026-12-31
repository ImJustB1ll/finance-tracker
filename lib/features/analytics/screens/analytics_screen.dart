import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:uuid/uuid.dart';

import '../../../app/theme/app_theme.dart';
import '../../../core/models/budget_record.dart';
import '../../../core/providers/finance_provider.dart';
import '../models/analytics_aggregator.dart';
import '../models/analytics_data.dart';
import '../widgets/balance_trend_card.dart';
import '../widgets/budget_form_sheet.dart';
import '../widgets/income_expense_card.dart';
import '../widgets/insights_card.dart';
import '../widgets/net_flow_hero.dart';
import '../widgets/period_selector.dart';
import '../widgets/planning_view.dart';
import '../widgets/spending_breakdown_card.dart';

enum _AnalyticsView { summary, planning }

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key, required this.isBalanceVisible});

  final bool isBalanceVisible;

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  AnalyticsPeriod _period = AnalyticsPeriod.month;
  _AnalyticsView _view = _AnalyticsView.summary;

  DateTime _planningMonth = DateTime(DateTime.now().year, DateTime.now().month);

  // ── Helpers ─────────────────────────────────────────────────────

  String _periodeKey(DateTime dt) =>
      '${dt.year.toString().padLeft(4, '0')}-'
      '${dt.month.toString().padLeft(2, '0')}';

  void _changePlanningMonth(int delta) {
    setState(() {
      _planningMonth = DateTime(
        _planningMonth.year,
        _planningMonth.month + delta,
      );
    });
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
      );
  }

  Future<void> _openBudgetForm({
    BudgetProgress? existing,
    String? periode,
  }) async {
    final targetPeriode = periode ?? existing?.budget.periode;
    if (targetPeriode == null) return;

    final result = await showBudgetFormSheet(
      context,
      existing: existing,
      periode: targetPeriode,
    );
    if (!mounted || result == null) return;

    final provider = context.read<FinanceProvider>();

    if (result.removeRequested && existing != null) {
      await provider.deleteBudget(existing.budget.id);
      if (mounted) _showMessage('Budget removed.');
      return;
    }

    final budget = result.budget;
    if (budget == null) return;

    await provider.saveBudget(budget);
    if (mounted) {
      _showMessage(result.isNew ? 'Budget added.' : 'Budget updated.');
    }
  }

  Future<void> _copyLastMonthPlan() async {
    final provider = context.read<FinanceProvider>();
    final targetPeriode = _periodeKey(_planningMonth);
    final previousMonth = DateTime(
      _planningMonth.year,
      _planningMonth.month - 1,
    );
    final previousPeriode = _periodeKey(previousMonth);

    final previousBudgets = provider.budgets
        .where((b) => b.periode == previousPeriode)
        .toList(growable: false);

    final targetBudgetedIds = provider.budgets
        .where((b) => b.periode == targetPeriode)
        .map((b) => b.kategoriId)
        .toSet();

    final activeCategoryIds = provider.categories
        .where((c) => c.isActive)
        .map((c) => c.id)
        .toSet();

    final toCopy = AnalyticsAggregator.filterCopyableBudgets(
      previousBudgets: previousBudgets,
      targetBudgetedCategoryIds: targetBudgetedIds,
      activeCategoryIds: activeCategoryIds,
    );

    if (toCopy.isEmpty) {
      _showMessage(
        'Nothing to copy — categories are already budgeted or archived.',
      );
      return;
    }

    for (final b in toCopy) {
      final newBudget = BudgetRecord(
        id: const Uuid().v4(),
        periode: targetPeriode,
        kategoriId: b.kategoriId,
        nominalRencana: b.nominalRencana,
        catatan: b.catatan,
        updatedAt: DateTime.now(),
      );
      await provider.saveBudget(newBudget);
    }

    if (!mounted) return;
    _showMessage('Copied ${toCopy.length} budget(s).');
  }

  // ── Build ───────────────────────────────────────────────────────

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final provider = context.watch<FinanceProvider>();

    return ColoredBox(
      color: palette.canvas,
      child: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 132),
          children: [
            Text(
              'Analytics',
              style: TextStyle(
                color: palette.ink,
                fontSize: 28,
                fontWeight: FontWeight.w700,
                letterSpacing: -0.6,
              ),
            ),
            const SizedBox(height: 16),

            _ViewToggle(
              view: _view,
              onChanged: (v) => setState(() => _view = v),
            ),
            const SizedBox(height: 16),

            if (_view == _AnalyticsView.summary)
              ..._buildSummary(provider)
            else
              ..._buildPlanning(provider),
          ],
        ),
      ),
    );
  }

  List<Widget> _buildSummary(FinanceProvider provider) {
    final snapshot = AnalyticsAggregator.compute(
      period: _period,
      transactions: provider.transactions,
      accounts: provider.accounts,
      categories: provider.categories,
    );

    return [
      PeriodSelector(
        selected: _period,
        onChanged: (p) => setState(() => _period = p),
      ),
      const SizedBox(height: 20),
      NetFlowHero(
        data: snapshot.periodData,
        isBalanceVisible: widget.isBalanceVisible,
      ),
      const SizedBox(height: 12),
      BalanceTrendCard(
        data: snapshot.periodData,
        isBalanceVisible: widget.isBalanceVisible,
      ),
      const SizedBox(height: 12),
      IncomeExpenseCard(data: snapshot.periodData),
      const SizedBox(height: 12),
      SpendingBreakdownCard(
        isBalanceVisible: widget.isBalanceVisible,
        slices: snapshot.spendingBreakdown,
        caption: snapshot.breakdownCaption,
      ),
      const SizedBox(height: 12),
      const InsightsCard(),
    ];
  }

  List<Widget> _buildPlanning(FinanceProvider provider) {
    final targetPeriode = _periodeKey(_planningMonth);
    final previousMonth = DateTime(
      _planningMonth.year,
      _planningMonth.month - 1,
    );
    final previousPeriode = _periodeKey(previousMonth);

    final items =
        provider.budgetProgress(_planningMonth.year, _planningMonth.month)
          ..sort((a, b) {
            final an = a.category?.nama ?? '';
            final bn = b.category?.nama ?? '';
            return an.compareTo(bn);
          });

    final targetBudgetedIds = provider.budgets
        .where((b) => b.periode == targetPeriode)
        .map((b) => b.kategoriId)
        .toSet();

    final activeCategoryIds = provider.categories
        .where((c) => c.isActive)
        .map((c) => c.id)
        .toSet();

    final canAddBudget = provider.activeExpenseCategories.any(
      (c) => !targetBudgetedIds.contains(c.id),
    );

    final previousBudgets = provider.budgets
        .where((b) => b.periode == previousPeriode)
        .toList(growable: false);

    final canCopyLastMonth = AnalyticsAggregator.filterCopyableBudgets(
      previousBudgets: previousBudgets,
      targetBudgetedCategoryIds: targetBudgetedIds,
      activeCategoryIds: activeCategoryIds,
    ).isNotEmpty;

    return [
      PlanningView(
        month: _planningMonth,
        items: items,
        isBalanceVisible: widget.isBalanceVisible,
        onPreviousMonth: () => _changePlanningMonth(-1),
        onNextMonth: () => _changePlanningMonth(1),
        onCopyLastMonth: _copyLastMonthPlan,
        onAddBudget: () => _openBudgetForm(periode: targetPeriode),
        onTapItem: (progress) => _openBudgetForm(existing: progress),
        canAddBudget: canAddBudget,
        canCopyLastMonth: canCopyLastMonth,
      ),
    ];
  }
}

// ── Local widgets ────────────────────────────────────────────────

class _ViewToggle extends StatelessWidget {
  const _ViewToggle({required this.view, required this.onChanged});

  final _AnalyticsView view;
  final ValueChanged<_AnalyticsView> onChanged;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: _SegmentPill(
            label: 'Summary',
            selected: view == _AnalyticsView.summary,
            onTap: () => onChanged(_AnalyticsView.summary),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: _SegmentPill(
            label: 'Planning',
            selected: view == _AnalyticsView.planning,
            onTap: () => onChanged(_AnalyticsView.planning),
          ),
        ),
      ],
    );
  }
}

class _SegmentPill extends StatelessWidget {
  const _SegmentPill({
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
          alignment: Alignment.center,
          child: Text(
            label,
            style: TextStyle(
              color: selected ? palette.ctaForeground : palette.ink,
              fontSize: 14,
              fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
            ),
          ),
        ),
      ),
    );
  }
}
