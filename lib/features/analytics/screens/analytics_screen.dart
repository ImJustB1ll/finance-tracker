import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_theme.dart';
import '../models/analytics_data.dart';
import '../widgets/balance_trend_card.dart';
import '../widgets/income_expense_card.dart';
import '../widgets/insights_card.dart';
import '../widgets/net_flow_hero.dart';
import '../widgets/period_selector.dart';
import '../widgets/spending_breakdown_card.dart';

class AnalyticsScreen extends StatefulWidget {
  const AnalyticsScreen({super.key, required this.isBalanceVisible});

  final bool isBalanceVisible;

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  AnalyticsPeriod _period = AnalyticsPeriod.month;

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

            PeriodSelector(
              selected: _period,
              onChanged: (p) => setState(() => _period = p),
            ),
            const SizedBox(height: 20),

            NetFlowHero(data: data, isBalanceVisible: widget.isBalanceVisible),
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
          ],
        ),
      ),
    );
  }
}
