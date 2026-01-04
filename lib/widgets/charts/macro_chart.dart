import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../utils/chart_helpers.dart';

/// Pie/donut chart showing macronutrient breakdown
class MacroChart extends StatefulWidget {
  final DailyNutrition nutrition;
  final bool showLegend;

  const MacroChart({
    super.key,
    required this.nutrition,
    this.showLegend = true,
  });

  @override
  State<MacroChart> createState() => _MacroChartState();
}

class _MacroChartState extends State<MacroChart> {
  int touchedIndex = -1;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    if (widget.nutrition.totalMacros == 0) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Text(
            'No macro data available',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
            ),
          ),
        ),
      );
    }

    return Column(
      children: [
        Expanded(
          child: PieChart(
            PieChartData(
              pieTouchData: PieTouchData(
                touchCallback: (FlTouchEvent event, pieTouchResponse) {
                  setState(() {
                    if (!event.isInterestedForInteractions ||
                        pieTouchResponse == null ||
                        pieTouchResponse.touchedSection == null) {
                      touchedIndex = -1;
                      return;
                    }
                    touchedIndex =
                        pieTouchResponse.touchedSection!.touchedSectionIndex;
                  });
                },
              ),
              borderData: FlBorderData(show: false),
              sectionsSpace: 2,
              centerSpaceRadius: 60,
              sections: _getSections(theme),
            ),
          ),
        ),
        if (widget.showLegend) ...[
          const SizedBox(height: 16),
          _buildLegend(theme),
        ],
      ],
    );
  }

  List<PieChartSectionData> _getSections(ThemeData theme) {
    final proteinColor = const Color(0xFFE91E63); // Pink
    final carbsColor = const Color(0xFF2196F3); // Blue
    final fatColor = const Color(0xFFFF9800); // Orange

    return [
      // Protein section
      PieChartSectionData(
        color: proteinColor,
        value: widget.nutrition.protein,
        title: touchedIndex == 0
            ? '${widget.nutrition.protein.toStringAsFixed(0)}g'
            : '${widget.nutrition.proteinPercentage.toStringAsFixed(0)}%',
        radius: touchedIndex == 0 ? 70 : 60,
        titleStyle: theme.textTheme.titleMedium?.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          shadows: [const Shadow(color: Colors.black26, blurRadius: 2)],
        ),
      ),
      // Carbs section
      PieChartSectionData(
        color: carbsColor,
        value: widget.nutrition.carbs,
        title: touchedIndex == 1
            ? '${widget.nutrition.carbs.toStringAsFixed(0)}g'
            : '${widget.nutrition.carbsPercentage.toStringAsFixed(0)}%',
        radius: touchedIndex == 1 ? 70 : 60,
        titleStyle: theme.textTheme.titleMedium?.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          shadows: [const Shadow(color: Colors.black26, blurRadius: 2)],
        ),
      ),
      // Fat section
      PieChartSectionData(
        color: fatColor,
        value: widget.nutrition.fat,
        title: touchedIndex == 2
            ? '${widget.nutrition.fat.toStringAsFixed(0)}g'
            : '${widget.nutrition.fatPercentage.toStringAsFixed(0)}%',
        radius: touchedIndex == 2 ? 70 : 60,
        titleStyle: theme.textTheme.titleMedium?.copyWith(
          color: Colors.white,
          fontWeight: FontWeight.bold,
          shadows: [const Shadow(color: Colors.black26, blurRadius: 2)],
        ),
      ),
    ];
  }

  Widget _buildLegend(ThemeData theme) {
    const proteinColor = Color(0xFFE91E63);
    const carbsColor = Color(0xFF2196F3);
    const fatColor = Color(0xFFFF9800);

    return Wrap(
      spacing: 16,
      runSpacing: 8,
      alignment: WrapAlignment.center,
      children: [
        _buildLegendItem(
          'Protein',
          proteinColor,
          widget.nutrition.protein,
          widget.nutrition.proteinPercentage,
          theme,
        ),
        _buildLegendItem(
          'Carbs',
          carbsColor,
          widget.nutrition.carbs,
          widget.nutrition.carbsPercentage,
          theme,
        ),
        _buildLegendItem(
          'Fat',
          fatColor,
          widget.nutrition.fat,
          widget.nutrition.fatPercentage,
          theme,
        ),
      ],
    );
  }

  Widget _buildLegendItem(
    String label,
    Color color,
    double grams,
    double percentage,
    ThemeData theme,
  ) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 8),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: theme.textTheme.bodySmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
            Text(
              '${grams.toStringAsFixed(0)}g (${percentage.toStringAsFixed(0)}%)',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

/// Summary card displaying macro breakdown with chart
class MacroBreakdownCard extends StatelessWidget {
  final DailyNutrition nutrition;

  const MacroBreakdownCard({super.key, required this.nutrition});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Macro Breakdown',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${nutrition.totalMacros.toStringAsFixed(0)}g total',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(height: 200, child: MacroChart(nutrition: nutrition)),
          ],
        ),
      ),
    );
  }
}
