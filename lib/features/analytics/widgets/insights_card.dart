import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';

/// Editorial text observations — typography-driven emphasis, no charts.
class InsightsCard extends StatelessWidget {
  const InsightsCard({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Container(
      decoration: BoxDecoration(
        color: palette.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: palette.hairline),
      ),
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Insights',
            style: AppTypography.sectionTitle.copyWith(
              color: palette.ink,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 6),
          _InsightLine(
            prefix: 'Dining spending is up ',
            emphasis: '23%',
            suffix: ' compared to last month.',
            emphasisColor: palette.expense,
            palette: palette,
          ),
          Divider(height: 1, color: palette.hairline),
          _InsightLine(
            prefix: 'You stayed ',
            emphasis: 'under budget',
            suffix: ' in 3 of 4 categories.',
            emphasisColor: palette.income,
            palette: palette,
          ),
          Divider(height: 1, color: palette.hairline),
          _InsightLine(
            prefix: 'Largest single expense was ',
            emphasis: 'Rent at \$2,400',
            suffix: '.',
            emphasisColor: palette.ink,
            palette: palette,
          ),
        ],
      ),
    );
  }
}

class _InsightLine extends StatelessWidget {
  const _InsightLine({
    required this.prefix,
    required this.emphasis,
    required this.suffix,
    required this.emphasisColor,
    required this.palette,
  });

  final String prefix;
  final String emphasis;
  final String suffix;
  final Color emphasisColor;
  final AppPalette palette;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 14),
      child: Text.rich(
        TextSpan(
          style: TextStyle(
            color: palette.ink,
            fontSize: 14,
            height: 1.45,
            fontWeight: FontWeight.w400,
          ),
          children: [
            TextSpan(text: prefix),
            TextSpan(
              text: emphasis,
              style: TextStyle(
                color: emphasisColor,
                fontWeight: FontWeight.w600,
              ),
            ),
            TextSpan(text: suffix),
          ],
        ),
      ),
    );
  }
}
