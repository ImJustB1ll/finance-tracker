import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme.dart';
import '../models/analytics_data.dart';
import '../models/budget_data.dart';
import '../widgets/balance_trend_card.dart';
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
  late List<BudgetPlanItem> _planItems;

  @override
  void initState() {
    super.initState();
    _planItems = BudgetData.forMonth(_planningMonth);
  }

  void _changePlanningMonth(int delta) {
    final next = DateTime(_planningMonth.year, _planningMonth.month + delta);
    setState(() {
      _planningMonth = next;
      _planItems = BudgetData.forMonth(next);
    });
  }

  void _copyLastMonthPlan() {
    final previous = DateTime(_planningMonth.year, _planningMonth.month - 1);
    final previousItems = BudgetData.forMonth(previous);

    if (previousItems.isEmpty) {
      _showMessage('No previous month plan to copy.');
      return;
    }

    final spentByName = {
      for (final item in _planItems) item.categoryName: item.spent,
    };

    setState(() {
      _planItems = previousItems.map((item) {
        return BudgetPlanItem(
          categoryName: item.categoryName,
          planned: item.planned,
          spent: spentByName[item.categoryName] ?? 0,
        );
      }).toList();
    });

    _showMessage("Copied last month's plan.");
  }

  void _showMessage(String message) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(content: Text(message), duration: const Duration(seconds: 2)),
      );
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final data = AnalyticsData.forPeriod(_period);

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

            if (_view == _AnalyticsView.summary) ...[
              PeriodSelector(
                selected: _period,
                onChanged: (p) => setState(() => _period = p),
              ),
              const SizedBox(height: 20),
              NetFlowHero(
                data: data,
                isBalanceVisible: widget.isBalanceVisible,
              ),
              const SizedBox(height: 12),
              BalanceTrendCard(
                data: data,
                isBalanceVisible: widget.isBalanceVisible,
              ),
              const SizedBox(height: 12),
              IncomeExpenseCard(data: data),
              const SizedBox(height: 12),
              SpendingBreakdownCard(isBalanceVisible: widget.isBalanceVisible),
              const SizedBox(height: 12),
              const InsightsCard(),
            ] else ...[
              PlanningView(
                month: _planningMonth,
                items: _planItems,
                isBalanceVisible: widget.isBalanceVisible,
                onPreviousMonth: () => _changePlanningMonth(-1),
                onNextMonth: () => _changePlanningMonth(1),
                onCopyLastMonth: _copyLastMonthPlan,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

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
