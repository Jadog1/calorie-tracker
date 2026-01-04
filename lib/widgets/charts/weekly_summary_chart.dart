import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../models/meal_entry.dart';
import '../../utils/chart_helpers.dart';

/// Bar chart showing weekly calorie summary with color coding
class WeeklySummaryChart extends StatefulWidget {
  final List<MealEntry> meals;
  final int? calorieTarget;
  final DateTime? weekStart;

  const WeeklySummaryChart({
    super.key,
    required this.meals,
    this.calorieTarget,
    this.weekStart,
  });

  @override
  State<WeeklySummaryChart> createState() => _WeeklySummaryChartState();
}

class _WeeklySummaryChartState extends State<WeeklySummaryChart> {
  int touchedIndex = -1;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final weekStart =
        widget.weekStart ?? ChartHelpers.getWeekStart(DateTime.now());

    // Aggregate meals by date
    final dailyData = ChartHelpers.aggregateMealsByDate(widget.meals);

    // Prepare bar chart data
    final barGroups = ChartHelpers.prepareWeeklySummaryData(
      dailyData,
      weekStart,
      widget.calorieTarget,
    );

    // Calculate max y value for the chart
    final maxCalories = barGroups
        .map((g) => g.barRods.first.toY)
        .reduce((a, b) => a > b ? a : b);
    final yMax = ((maxCalories + 200) / 500).ceil() * 500.0;

    return Column(
      children: [
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(right: 16, top: 8, bottom: 8),
            child: BarChart(
              BarChartData(
                alignment: BarChartAlignment.spaceAround,
                maxY: yMax,
                barTouchData: BarTouchData(
                  enabled: true,
                  touchCallback: (FlTouchEvent event, barTouchResponse) {
                    setState(() {
                      if (!event.isInterestedForInteractions ||
                          barTouchResponse == null ||
                          barTouchResponse.spot == null) {
                        touchedIndex = -1;
                        return;
                      }
                      touchedIndex =
                          barTouchResponse.spot!.touchedBarGroupIndex;
                    });
                  },
                  touchTooltipData: BarTouchTooltipData(
                    getTooltipColor: (group) =>
                        theme.colorScheme.surfaceContainerHighest,
                    tooltipRoundedRadius: 8,
                    tooltipPadding: const EdgeInsets.all(8),
                    getTooltipItem: (group, groupIndex, rod, rodIndex) {
                      final date = weekStart.add(Duration(days: groupIndex));
                      final weekday = ChartHelpers.getWeekdayAbbr(date.weekday);
                      return BarTooltipItem(
                        '$weekday\n${rod.toY.toInt()} cal',
                        theme.textTheme.bodySmall!.copyWith(
                          color: theme.colorScheme.onSurface,
                          fontWeight: FontWeight.bold,
                        ),
                      );
                    },
                  ),
                ),
                titlesData: FlTitlesData(
                  show: true,
                  rightTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  topTitles: const AxisTitles(
                    sideTitles: SideTitles(showTitles: false),
                  ),
                  bottomTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      getTitlesWidget: (value, meta) {
                        final date = weekStart.add(
                          Duration(days: value.toInt()),
                        );
                        final weekday = ChartHelpers.getWeekdayAbbr(
                          date.weekday,
                        );
                        return SideTitleWidget(
                          meta: meta,
                          child: Text(
                            weekday[0], // First letter only
                            style: theme.textTheme.bodySmall?.copyWith(
                              fontWeight: value.toInt() == touchedIndex
                                  ? FontWeight.bold
                                  : FontWeight.normal,
                            ),
                          ),
                        );
                      },
                      reservedSize: 30,
                    ),
                  ),
                  leftTitles: AxisTitles(
                    sideTitles: SideTitles(
                      showTitles: true,
                      reservedSize: 45,
                      interval: 500,
                      getTitlesWidget: (value, meta) {
                        return Text(
                          value.toInt().toString(),
                          style: theme.textTheme.bodySmall,
                        );
                      },
                    ),
                  ),
                ),
                borderData: FlBorderData(
                  show: true,
                  border: Border(
                    bottom: BorderSide(color: theme.colorScheme.outline),
                    left: BorderSide(color: theme.colorScheme.outline),
                  ),
                ),
                gridData: FlGridData(
                  show: true,
                  drawVerticalLine: false,
                  horizontalInterval: 500,
                  getDrawingHorizontalLine: (value) {
                    return FlLine(
                      color: theme.colorScheme.outlineVariant,
                      strokeWidth: 1,
                    );
                  },
                ),
                barGroups: barGroups.map((group) {
                  final isTouched = group.x == touchedIndex;
                  return BarChartGroupData(
                    x: group.x,
                    barRods: [
                      BarChartRodData(
                        toY: group.barRods.first.toY,
                        color: group.barRods.first.color,
                        width: isTouched ? 24 : 20,
                        borderRadius: const BorderRadius.only(
                          topLeft: Radius.circular(4),
                          topRight: Radius.circular(4),
                        ),
                      ),
                    ],
                  );
                }).toList(),
                extraLinesData: ExtraLinesData(
                  horizontalLines: widget.calorieTarget != null
                      ? [
                          HorizontalLine(
                            y: widget.calorieTarget!.toDouble(),
                            color: theme.colorScheme.tertiary.withValues(
                              alpha: 0.5,
                            ),
                            strokeWidth: 2,
                            dashArray: [5, 5],
                            label: HorizontalLineLabel(
                              show: true,
                              alignment: Alignment.topRight,
                              padding: const EdgeInsets.only(
                                right: 5,
                                bottom: 5,
                              ),
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.colorScheme.tertiary,
                                fontWeight: FontWeight.bold,
                              ),
                              labelResolver: (line) => 'Target',
                            ),
                          ),
                        ]
                      : [],
                ),
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.only(left: 8.0, top: 8.0),
          child: _buildLegend(theme),
        ),
      ],
    );
  }

  Widget _buildLegend(ThemeData theme) {
    return Wrap(
      spacing: 16,
      runSpacing: 4,
      children: [
        _buildLegendItem('Under', const Color(0xFF2196F3), theme),
        _buildLegendItem('On Target', const Color(0xFF4CAF50), theme),
        _buildLegendItem('Over', const Color(0xFFF44336), theme),
      ],
    );
  }

  Widget _buildLegendItem(String label, Color color, ThemeData theme) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 16,
          height: 16,
          decoration: BoxDecoration(
            color: color,
            borderRadius: BorderRadius.circular(2),
          ),
        ),
        const SizedBox(width: 6),
        Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
          ),
        ),
      ],
    );
  }
}

/// Card widget displaying the weekly summary chart
class WeeklySummaryCard extends StatelessWidget {
  final List<MealEntry> meals;
  final int? calorieTarget;
  final DateTime? weekStart;

  const WeeklySummaryCard({
    super.key,
    required this.meals,
    this.calorieTarget,
    this.weekStart,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final effectiveWeekStart =
        weekStart ?? ChartHelpers.getWeekStart(DateTime.now());

    // Calculate weekly total
    final dailyData = ChartHelpers.aggregateMealsByDate(meals);
    double weeklyTotal = 0;
    for (var i = 0; i < 7; i++) {
      final date = effectiveWeekStart.add(Duration(days: i));
      final dateKey = DateTime(date.year, date.month, date.day);
      weeklyTotal += dailyData[dateKey]?.calories ?? 0;
    }

    final weeklyAverage = weeklyTotal / 7;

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
                  'This Week',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      '${weeklyTotal.toInt()} cal',
                      style: theme.textTheme.titleSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'Avg: ${weeklyAverage.toInt()} cal/day',
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: theme.colorScheme.onSurface.withValues(
                          alpha: 0.7,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 200,
              child: WeeklySummaryChart(
                meals: meals,
                calorieTarget: calorieTarget,
                weekStart: effectiveWeekStart,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
