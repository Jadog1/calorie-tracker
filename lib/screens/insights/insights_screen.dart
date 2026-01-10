import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../models/meal_entry.dart';
import '../../models/weight_entry.dart';
import '../../models/goal.dart';
import '../../services/meal_service.dart';
import '../../services/weight_service.dart';
import '../../services/goal_service.dart';
import '../../widgets/charts/calorie_chart.dart';
import '../../widgets/charts/weight_chart.dart';
import '../../widgets/charts/macro_chart.dart';
import '../../widgets/charts/weekly_summary_chart.dart';
import '../../utils/chart_helpers.dart';

/// Main insights screen displaying charts and trend analytics
class InsightsScreen extends StatefulWidget {
  const InsightsScreen({super.key});

  @override
  State<InsightsScreen> createState() => _InsightsScreenState();
}

class _InsightsScreenState extends State<InsightsScreen> {
  final MealService _mealService = MealService();
  final WeightService _weightService = WeightService();
  final GoalService _goalService = GoalService();

  CalorieChartTimeRange _calorieTimeRange = CalorieChartTimeRange.week;
  WeightChartTimeRange _weightTimeRange = WeightChartTimeRange.month;

  List<MealEntry> _meals = [];
  List<WeightEntry> _weights = [];
  Goal? _activeGoal;
  bool _isLoading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    if (!mounted) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final userId = FirebaseAuth.instance.currentUser?.uid;
      if (userId == null) {
        throw Exception('User not authenticated');
      }

      // Calculate date ranges based on selected time ranges
      final now = DateTime.now();
      final endDate = DateTime(now.year, now.month, now.day, 23, 59, 59);

      // Get meals based on the longer time range to cover both charts
      final maxDays = _calorieTimeRange == CalorieChartTimeRange.threeMonths
          ? 90
          : _calorieTimeRange == CalorieChartTimeRange.month
          ? 30
          : 7;
      final mealStartDate = endDate.subtract(Duration(days: maxDays));

      // Load data in parallel
      final results = await Future.wait([
        _mealService.getMealsForDateRange(userId, mealStartDate, endDate),
        _weightService.getWeightHistory(userId),
        _goalService.getActiveGoal(userId),
      ]);

      if (!mounted) return;

      setState(() {
        _meals = results[0] as List<MealEntry>;
        _weights = results[1] as List<WeightEntry>;
        _activeGoal = results[2] as Goal?;
        _isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Insights'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
            tooltip: 'Refresh data',
          ),
        ],
      ),
      body: _buildBody(theme),
    );
  }

  Widget _buildBody(ThemeData theme) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                Icons.error_outline,
                size: 64,
                color: theme.colorScheme.error,
              ),
              const SizedBox(height: 16),
              Text('Error loading insights', style: theme.textTheme.titleLarge),
              const SizedBox(height: 8),
              Text(
                _error!,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.error,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: _loadData,
                icon: const Icon(Icons.refresh),
                label: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadData,
      child: ListView(
        padding: const EdgeInsets.all(16.0),
        children: [
          // Summary statistics
          _buildSummaryCards(theme),
          const SizedBox(height: 24),

          // Weekly summary
          _buildWeeklySummarySection(theme),
          const SizedBox(height: 24),

          // Calorie trend
          _buildCalorieTrendSection(theme),
          const SizedBox(height: 24),

          // Today's macros
          _buildMacroSection(theme),
          const SizedBox(height: 24),

          // Weight trend
          if (_weights.isNotEmpty) _buildWeightTrendSection(theme),
        ],
      ),
    );
  }

  Widget _buildSummaryCards(ThemeData theme) {
    // Calculate statistics
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final weekStart = ChartHelpers.getWeekStart(today);

    final dailyData = ChartHelpers.aggregateMealsByDate(_meals);
    final todayData = dailyData[today];
    final weeklyAvg = ChartHelpers.calculateAverageCalories(
      dailyData,
      weekStart,
      today,
    );

    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            'Today',
            '${todayData?.calories.toInt() ?? 0}',
            'calories',
            Icons.restaurant,
            theme.colorScheme.primary,
            theme,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            'Week Avg',
            weeklyAvg.toInt().toString(),
            'cal/day',
            Icons.calendar_today,
            theme.colorScheme.secondary,
            theme,
          ),
        ),
        if (_weights.isNotEmpty) ...[
          const SizedBox(width: 12),
          Expanded(
            child: _buildStatCard(
              'Weight',
              (_weights.first.weight * 2.20462).toStringAsFixed(1),
              'lbs',
              Icons.monitor_weight,
              theme.colorScheme.tertiary,
              theme,
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildStatCard(
    String label,
    String value,
    String unit,
    IconData icon,
    Color color,
    ThemeData theme,
  ) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            Icon(icon, color: color, size: 32),
            const SizedBox(height: 8),
            Text(
              value,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            Text(
              unit,
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: theme.textTheme.bodyMedium?.copyWith(
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWeeklySummarySection(ThemeData theme) {
    return WeeklySummaryCard(
      meals: _meals,
      calorieTarget: _activeGoal?.dailyCalorieTarget,
    );
  }

  Widget _buildCalorieTrendSection(ThemeData theme) {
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
                  'Calorie Trend',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Flexible(child: _buildCalorieTimeRangeSelector(theme)),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 250,
              child: CalorieChart(
                meals: _meals,
                calorieTarget: _activeGoal?.dailyCalorieTarget,
                timeRange: _calorieTimeRange,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMacroSection(ThemeData theme) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final dailyData = ChartHelpers.aggregateMealsByDate(_meals);
    final todayData = dailyData[today];

    if (todayData == null || todayData.totalMacros == 0) {
      return Card(
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Text(
                'Today\'s Macros',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 16),
              Text(
                'No macro data available for today',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurface.withValues(alpha: 0.6),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return SizedBox(
      width: double.infinity,
      child: MacroBreakdownCard(nutrition: todayData),
    );
  }

  Widget _buildWeightTrendSection(ThemeData theme) {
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
                  'Weight Trend',
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Flexible(child: _buildWeightTimeRangeSelector(theme)),
              ],
            ),
            const SizedBox(height: 16),
            SizedBox(
              height: 250,
              child: WeightChart(
                weights: _weights
                    .map((w) => w.copyWith(weight: w.weight * 2.20462))
                    .toList(),
                targetWeight: _activeGoal?.targetWeight != null
                    ? _activeGoal!.targetWeight! * 2.20462
                    : null,
                timeRange: _weightTimeRange,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCalorieTimeRangeSelector(ThemeData theme) {
    final isSmallScreen = MediaQuery.of(context).size.width < 450;

    if (isSmallScreen) {
      return DropdownButton<CalorieChartTimeRange>(
        value: _calorieTimeRange,
        underline: const SizedBox(),
        icon: const Icon(Icons.keyboard_arrow_down),
        items: [
          _buildCalorieDropdownItem(CalorieChartTimeRange.week, '7D'),
          _buildCalorieDropdownItem(CalorieChartTimeRange.month, '1M'),
          _buildCalorieDropdownItem(CalorieChartTimeRange.threeMonths, '3M'),
        ],
        onChanged: (value) {
          if (value != null) {
            setState(() {
              _calorieTimeRange = value;
            });
            _loadData();
          }
        },
      );
    }

    return SegmentedButton<CalorieChartTimeRange>(
      segments: const [
        ButtonSegment(value: CalorieChartTimeRange.week, label: Text('7D')),
        ButtonSegment(value: CalorieChartTimeRange.month, label: Text('1M')),
        ButtonSegment(
          value: CalorieChartTimeRange.threeMonths,
          label: Text('3M'),
        ),
      ],
      selected: {_calorieTimeRange},
      onSelectionChanged: (Set<CalorieChartTimeRange> selection) {
        setState(() {
          _calorieTimeRange = selection.first;
        });
        _loadData();
      },
    );
  }

  DropdownMenuItem<CalorieChartTimeRange> _buildCalorieDropdownItem(
    CalorieChartTimeRange value,
    String label,
  ) {
    return DropdownMenuItem(value: value, child: Text(label));
  }

  Widget _buildWeightTimeRangeSelector(ThemeData theme) {
    final isSmallScreen = MediaQuery.of(context).size.width < 450;

    if (isSmallScreen) {
      return DropdownButton<WeightChartTimeRange>(
        value: _weightTimeRange,
        underline: const SizedBox(),
        icon: const Icon(Icons.keyboard_arrow_down),
        items: [
          _buildWeightDropdownItem(WeightChartTimeRange.month, '1M'),
          _buildWeightDropdownItem(WeightChartTimeRange.threeMonths, '3M'),
          _buildWeightDropdownItem(WeightChartTimeRange.sixMonths, '6M'),
          _buildWeightDropdownItem(WeightChartTimeRange.year, '1Y'),
        ],
        onChanged: (value) {
          if (value != null) {
            setState(() {
              _weightTimeRange = value;
            });
          }
        },
      );
    }

    return SegmentedButton<WeightChartTimeRange>(
      segments: const [
        ButtonSegment(value: WeightChartTimeRange.month, label: Text('1M')),
        ButtonSegment(
          value: WeightChartTimeRange.threeMonths,
          label: Text('3M'),
        ),
        ButtonSegment(value: WeightChartTimeRange.sixMonths, label: Text('6M')),
        ButtonSegment(value: WeightChartTimeRange.year, label: Text('1Y')),
      ],
      selected: {_weightTimeRange},
      onSelectionChanged: (Set<WeightChartTimeRange> selection) {
        setState(() {
          _weightTimeRange = selection.first;
        });
      },
    );
  }

  DropdownMenuItem<WeightChartTimeRange> _buildWeightDropdownItem(
    WeightChartTimeRange value,
    String label,
  ) {
    return DropdownMenuItem(value: value, child: Text(label));
  }
}
