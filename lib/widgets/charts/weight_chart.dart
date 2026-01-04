import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';
import '../../models/weight_entry.dart';
import '../../utils/chart_helpers.dart';

/// Time range options for the weight chart
enum WeightChartTimeRange { month, threeMonths, sixMonths, year }

/// Line chart widget showing weight trends over time with trend line
class WeightChart extends StatefulWidget {
  final List<WeightEntry> weights;
  final double? targetWeight;
  final WeightChartTimeRange timeRange;

  const WeightChart({
    super.key,
    required this.weights,
    this.targetWeight,
    this.timeRange = WeightChartTimeRange.month,
  });

  @override
  State<WeightChart> createState() => _WeightChartState();
}

class _WeightChartState extends State<WeightChart> {
  int? touchedSpotIndex;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final now = DateTime.now();
    final endDate = DateTime(now.year, now.month, now.day);

    // Calculate start date based on time range
    final startDate = switch (widget.timeRange) {
      WeightChartTimeRange.month => endDate.subtract(const Duration(days: 29)),
      WeightChartTimeRange.threeMonths => endDate.subtract(
        const Duration(days: 89),
      ),
      WeightChartTimeRange.sixMonths => endDate.subtract(
        const Duration(days: 179),
      ),
      WeightChartTimeRange.year => endDate.subtract(const Duration(days: 364)),
    };

    // Filter and prepare weight data points
    final filteredWeights = widget.weights
        .where(
          (w) =>
              w.date.isAfter(startDate.subtract(const Duration(days: 1))) &&
              w.date.isBefore(endDate.add(const Duration(days: 1))),
        )
        .toList();

    if (filteredWeights.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Text(
            'No weight data available for this time range',
            style: theme.textTheme.bodyMedium?.copyWith(
              color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
            ),
          ),
        ),
      );
    }

    // Prepare data points
    final spots = ChartHelpers.prepareWeightDataPoints(
      filteredWeights,
      startDate,
      endDate,
    );
    final trendSpots = ChartHelpers.calculateWeightTrendLine(spots);

    // Calculate y-axis bounds
    final maxWeight = spots.map((s) => s.y).reduce((a, b) => a > b ? a : b);
    final minWeight = spots.map((s) => s.y).reduce((a, b) => a < b ? a : b);
    final range = maxWeight - minWeight;
    final yMax = maxWeight + (range * 0.1) + 5;
    final yMin = (minWeight - (range * 0.1) - 5)
        .clamp(0.0, double.infinity)
        .toDouble();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (touchedSpotIndex != null && touchedSpotIndex! < spots.length) ...[
          _buildSpotDetails(
            spots[touchedSpotIndex!],
            filteredWeights,
            startDate,
            theme,
          ),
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
                      interval: _getBottomInterval(),
                      getTitlesWidget: (value, meta) {
                        final date = startDate.add(
                          Duration(days: value.toInt()),
                        );
                        return SideTitleWidget(
                          meta: meta,
                          child: Text(
                            '${date.month}/${date.day}',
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
                      getTitlesWidget: (value, meta) {
                        return Text(
                          value.toStringAsFixed(0),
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
                minY: yMin,
                maxY: yMax,
                lineBarsData: [
                  // Target weight line
                  if (widget.targetWeight != null)
                    LineChartBarData(
                      spots: [
                        FlSpot(0, widget.targetWeight!),
                        FlSpot(
                          endDate.difference(startDate).inDays.toDouble(),
                          widget.targetWeight!,
                        ),
                      ],
                      isCurved: false,
                      color: theme.colorScheme.tertiary.withValues(alpha: 0.5),
                      barWidth: 2,
                      dotData: const FlDotData(show: false),
                      dashArray: [5, 5],
                    ),
                  // Trend line
                  if (trendSpots.isNotEmpty)
                    LineChartBarData(
                      spots: trendSpots,
                      isCurved: false,
                      color: theme.colorScheme.secondary.withValues(alpha: 0.5),
                      barWidth: 2,
                      dotData: const FlDotData(show: false),
                      dashArray: [8, 4],
                    ),
                  // Actual weight line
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

                        // Find the actual weight spot (last line bar)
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
                      // Only show tooltip for the actual weight line
                      final spot = touchedSpots.lastOrNull;
                      if (spot == null) return [];

                      final date = startDate.add(
                        Duration(days: spot.x.toInt()),
                      );
                      return [
                        LineTooltipItem(
                          '${ChartHelpers.formatChartDate(date)}\n${spot.y.toStringAsFixed(1)} lbs',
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
        _buildLegend(theme),
      ],
    );
  }

  double _getBottomInterval() {
    return switch (widget.timeRange) {
      WeightChartTimeRange.month => 5,
      WeightChartTimeRange.threeMonths => 15,
      WeightChartTimeRange.sixMonths => 30,
      WeightChartTimeRange.year => 60,
    };
  }

  Widget _buildSpotDetails(
    FlSpot spot,
    List<WeightEntry> weights,
    DateTime startDate,
    ThemeData theme,
  ) {
    final date = startDate.add(Duration(days: spot.x.toInt()));
    final weight = spot.y;
    final target = widget.targetWeight;

    String status = '';
    Color statusColor = theme.colorScheme.onSurface;

    if (target != null) {
      final diff = weight - target;
      if (diff.abs() < 1) {
        status = 'At target';
        statusColor = Colors.green;
      } else if (diff > 0) {
        status = '${diff.toStringAsFixed(1)} lbs above';
        statusColor = Colors.orange;
      } else {
        status = '${diff.abs().toStringAsFixed(1)} lbs below';
        statusColor = Colors.blue;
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
          Text(
            '${weight.toStringAsFixed(1)} lbs',
            style: theme.textTheme.titleSmall,
          ),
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

  Widget _buildLegend(ThemeData theme) {
    return Padding(
      padding: const EdgeInsets.only(left: 8.0, top: 4.0),
      child: Wrap(
        spacing: 16,
        runSpacing: 4,
        children: [
          if (widget.targetWeight != null)
            Row(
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
                  'Target: ${widget.targetWeight!.toStringAsFixed(1)} lbs',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                  ),
                ),
              ],
            ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 20,
                height: 2,
                decoration: BoxDecoration(
                  color: theme.colorScheme.secondary.withValues(alpha: 0.5),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                'Trend',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.7),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
