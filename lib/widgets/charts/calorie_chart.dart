import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../models/meal_entry.dart';
import '../../utils/chart_helpers.dart';

/// Time range options for the calorie chart
enum CalorieChartTimeRange { week, month, threeMonths }

/// Line chart widget showing daily calorie trends over time
class CalorieChart extends StatefulWidget {
  final List<MealEntry> meals;
  final int? calorieTarget;
  final CalorieChartTimeRange timeRange;

  const CalorieChart({
    super.key,
    required this.meals,
    this.calorieTarget,
    this.timeRange = CalorieChartTimeRange.week,
  });

  @override
  State<CalorieChart> createState() => _CalorieChartState();
}

class _CalorieChartState extends State<CalorieChart> {
  int? touchedSpotIndex;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final now = DateTime.now();
    final endDate = DateTime(now.year, now.month, now.day);

    // Calculate start date based on time range
    final startDate = switch (widget.timeRange) {
      CalorieChartTimeRange.week => endDate.subtract(const Duration(days: 6)),
      CalorieChartTimeRange.month => endDate.subtract(const Duration(days: 29)),
      CalorieChartTimeRange.threeMonths => endDate.subtract(
        const Duration(days: 89),
      ),
    };

    // Aggregate meals by date
    final dailyData = ChartHelpers.aggregateMealsByDate(widget.meals);

    // Prepare data points
    final spots = ChartHelpers.prepareCalorieDataPoints(
      dailyData,
      startDate,
      endDate,
    );

    if (spots.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Text(
            'No calorie data available for this time range',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
            ),
          ),
        ),
      );
    }

    // Calculate y-axis bounds
    final maxCalories = spots.map((s) => s.y).reduce((a, b) => a > b ? a : b);
    final minCalories = spots.map((s) => s.y).reduce((a, b) => a < b ? a : b);
    final yMax = ((maxCalories + 200) / 500).ceil() * 500.0;
    final yMin = ((minCalories - 200) / 500).floor() * 500.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (touchedSpotIndex != null && touchedSpotIndex! < spots.length) ...[
          _buildSpotDetails(spots[touchedSpotIndex!], startDate, theme),
          const SizedBox(height: 8),
        ],
        Expanded(
          child: Padding(
            padding: const EdgeInsets.only(right: 16, top: 8, bottom: 8),
            child: LineChart(
              LineChartData(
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
                      reservedSize: 30,
                      interval: widget.timeRange == CalorieChartTimeRange.week
                          ? 1
                          : widget.timeRange == CalorieChartTimeRange.month
                          ? 5
                          : 15,
                      getTitlesWidget: (value, meta) {
                        final date = startDate.add(
                          Duration(days: value.toInt()),
                        );
                        return SideTitleWidget(
                          meta: meta,
                          child: Text(
                            widget.timeRange == CalorieChartTimeRange.week
                                ? ChartHelpers.getWeekdayAbbr(date.weekday)[0]
                                : '${date.month}/${date.day}',
                            style: theme.textTheme.bodySmall,
                          ),
                        );
                      },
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
                minX: 0,
                maxX: endDate.difference(startDate).inDays.toDouble(),
                minY: yMin.clamp(0, double.infinity),
                maxY: yMax,
                lineBarsData: [
                  // Calorie target line
                  if (widget.calorieTarget != null)
                    LineChartBarData(
                      spots: [
                        FlSpot(0, widget.calorieTarget!.toDouble()),
                        FlSpot(
                          endDate.difference(startDate).inDays.toDouble(),
                          widget.calorieTarget!.toDouble(),
                        ),
                      ],
                      isCurved: false,
                      color: theme.colorScheme.tertiary.withValues(alpha: 0.5),
                      barWidth: 2,
                      dotData: const FlDotData(show: false),
                      dashArray: [5, 5],
                    ),
                  // Actual calories line
                  LineChartBarData(
                    spots: spots,
                    isCurved: true,
                    color: theme.colorScheme.primary,
                    barWidth: 3,
                    isStrokeCapRound: true,
                    dotData: FlDotData(
                      show: true,
                      getDotPainter: (spot, percent, barData, index) {
                        return FlDotCirclePainter(
                          radius: index == touchedSpotIndex ? 6 : 4,
                          color: theme.colorScheme.primary,
                          strokeWidth: 2,
                          strokeColor: theme.colorScheme.surface,
                        );
                      },
                    ),
                    belowBarData: BarAreaData(
                      show: true,
                      color: theme.colorScheme.primary.withValues(alpha: 0.1),
                    ),
                  ),
                ],
                lineTouchData: LineTouchData(
                  enabled: true,
                  touchCallback:
                      (FlTouchEvent event, LineTouchResponse? response) {
                        if (!event.isInterestedForInteractions ||
                            response == null ||
                            response.lineBarSpots == null) {
                          setState(() {
                            touchedSpotIndex = null;
                          });
                          return;
                        }

                        // Find the actual calories spot (last line bar)
                        final spot = response.lineBarSpots!.lastOrNull;
                        if (spot != null) {
                          setState(() {
                            touchedSpotIndex = spot.spotIndex;
                          });
                        }
                      },
                  touchTooltipData: LineTouchTooltipData(
                    getTooltipColor: (touchedSpot) =>
                        theme.colorScheme.surfaceContainerHighest,
                    tooltipRoundedRadius: 8,
                    tooltipPadding: const EdgeInsets.all(8),
                    getTooltipItems: (List<LineBarSpot> touchedSpots) {
                      // Only show tooltip for the actual calories line
                      final spot = touchedSpots.lastOrNull;
                      if (spot == null) return [];

                      final date = startDate.add(
                        Duration(days: spot.x.toInt()),
                      );
                      return [
                        LineTooltipItem(
                          '${ChartHelpers.formatChartDate(date)}\n${spot.y.toInt()} cal',
                          theme.textTheme.bodySmall!.copyWith(
                            color: theme.colorScheme.onSurface,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ];
                    },
                  ),
                ),
              ),
            ),
          ),
        ),
        if (widget.calorieTarget != null)
          Padding(
            padding: const EdgeInsets.only(left: 8.0, top: 4.0),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 20,
                  height: 2,
                  decoration: BoxDecoration(
                    color: theme.colorScheme.tertiary.withValues(alpha: 0.5),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'Target: ${widget.calorieTarget} cal',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildSpotDetails(FlSpot spot, DateTime startDate, ThemeData theme) {
    final date = startDate.add(Duration(days: spot.x.toInt()));
    final calories = spot.y.toInt();
    final target = widget.calorieTarget;

    String status = '';
    Color statusColor = theme.colorScheme.onSurface;

    if (target != null) {
      final diff = calories - target;
      if (diff.abs() < target * 0.1) {
        status = 'On target';
        statusColor = Colors.green;
      } else if (diff < 0) {
        status = '${diff.abs()} under';
        statusColor = Colors.blue;
      } else {
        status = '$diff over';
        statusColor = Colors.red;
      }
    }

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8.0),
      child: Row(
        children: [
          Text(
            ChartHelpers.formatChartDate(date),
            style: theme.textTheme.titleSmall?.copyWith(
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(width: 8),
          Text('$calories cal', style: theme.textTheme.titleSmall),
          if (status.isNotEmpty) ...[
            const SizedBox(width: 8),
            Text(
              status,
              style: theme.textTheme.bodySmall?.copyWith(
                color: statusColor,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
