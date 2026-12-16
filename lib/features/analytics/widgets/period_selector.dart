import 'package:flutter/services.dart' show HapticFeedback;
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../app/theme/app_theme.dart';
import '../models/analytics_data.dart';

class PeriodSelector extends StatelessWidget {
  const PeriodSelector({
    super.key,
    required this.selected,
    required this.onChanged,
  });

  final AnalyticsPeriod selected;
  final ValueChanged<AnalyticsPeriod> onChanged;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;

    return Row(
      children: [
        for (final period in AnalyticsPeriod.values) ...[
          Expanded(
            child: _PeriodPill(
              label: period.label,
              selected: period == selected,
              onTap: () {
                HapticFeedback.selectionClick();
                onChanged(period);
              },
              palette: palette,
            ),
          ),
          if (period != AnalyticsPeriod.values.last) const SizedBox(width: 8),
        ],
      ],
    );
  }
}

class _PeriodPill extends StatelessWidget {
  const _PeriodPill({
    required this.label,
    required this.selected,
    required this.onTap,
    required this.palette,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final AppPalette palette;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: Material(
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
            height: 40,
            alignment: Alignment.center,
            child: Text(
              label,
              style: TextStyle(
                color: selected ? palette.ctaForeground : palette.ink,
                fontSize: 13,
                fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
