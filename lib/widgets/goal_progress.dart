import 'package:flutter/material.dart';
import '../models/goal.dart';
import '../services/weight_service.dart';
import '../services/meal_service.dart';
import '../providers/weight_provider.dart';
import 'package:provider/provider.dart';

class GoalProgress extends StatefulWidget {
  final Goal goal;
  final String userId;

  const GoalProgress({super.key, required this.goal, required this.userId});

  @override
  State<GoalProgress> createState() => _GoalProgressState();
}

class _GoalProgressState extends State<GoalProgress> {
  final WeightService _weightService = WeightService();
  final MealService _mealService = MealService();

  double? _currentWeight;
  double? _startWeight;
  double _averageDailyCalories = 0.0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProgressData();
  }

  Future<void> _loadProgressData() async {
    try {
      // Get current weight (most recent entry)
      final weights = await _weightService.getWeightHistory(
        widget.userId,
        limit: 1,
      );
      if (weights.isNotEmpty) {
        _currentWeight = weights.first.weight;
      }

      // Get weight at start of goal
      final allWeights = await _weightService.getWeightHistory(widget.userId);
      final startWeights = allWeights.where(
        (w) =>
            w.date.isBefore(widget.goal.startDate) ||
            w.date.isAtSameMomentAs(widget.goal.startDate),
      );
      if (startWeights.isNotEmpty) {
        _startWeight = startWeights.first.weight;
      }

      // Calculate average daily calories since goal started
      final daysSinceStart = DateTime.now()
          .difference(widget.goal.startDate)
          .inDays;
      if (daysSinceStart > 0) {
        final mealsInRange = await _mealService.getMealsForDateRange(
          widget.userId,
          widget.goal.startDate,
          DateTime.now(),
        );

        final totalCalories = mealsInRange.fold<double>(
          0.0,
          (sum, meal) => sum + meal.calories,
        );

        _averageDailyCalories = totalCalories / daysSinceStart;
      }

      setState(() {
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Card(
        child: Padding(
          padding: EdgeInsets.all(16.0),
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    }

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Goal Progress',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            _buildGoalTypeInfo(),
            const SizedBox(height: 16),
            if (widget.goal.targetDate != null) _buildDaysRemaining(),
            const SizedBox(height: 16),
            if (widget.goal.targetWeight != null && _currentWeight != null)
              _buildWeightProgress(),
            const SizedBox(height: 16),
            _buildCalorieProgress(),
          ],
        ),
      ),
    );
  }

  Widget _buildGoalTypeInfo() {
    String goalTypeText;
    IconData goalIcon;
    Color goalColor;

    switch (widget.goal.goalType) {
      case GoalType.weightLoss:
        goalTypeText = 'Weight Loss';
        goalIcon = Icons.trending_down;
        goalColor = Colors.blue;
        break;
      case GoalType.weightGain:
        goalTypeText = 'Weight Gain';
        goalIcon = Icons.trending_up;
        goalColor = Colors.green;
        break;
      case GoalType.maintenance:
        goalTypeText = 'Weight Maintenance';
        goalIcon = Icons.trending_flat;
        goalColor = Colors.orange;
        break;
    }

    return Row(
      children: [
        Icon(goalIcon, color: goalColor, size: 32),
        const SizedBox(width: 8),
        Text(
          goalTypeText,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: goalColor,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildDaysRemaining() {
    final now = DateTime.now();
    final targetDate = widget.goal.targetDate!;
    final daysRemaining = targetDate.difference(now).inDays;
    final totalDays = targetDate.difference(widget.goal.startDate).inDays;
    final progress = totalDays > 0
        ? (totalDays - daysRemaining) / totalDays
        : 0.0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Days Remaining',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            Text(
              '$daysRemaining days',
              style: Theme.of(
                context,
              ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: progress.clamp(0.0, 1.0),
          backgroundColor: Colors.grey[300],
          valueColor: AlwaysStoppedAnimation<Color>(
            daysRemaining < 0 ? Colors.red : Colors.blue,
          ),
        ),
      ],
    );
  }

  Widget _buildWeightProgress() {
    final targetWeight = widget.goal.targetWeight!;
    final currentWeight = _currentWeight!;
    final startWeight = _startWeight ?? currentWeight;

    final totalWeightChange = targetWeight - startWeight;
    final currentWeightChange = currentWeight - startWeight;

    final progress = totalWeightChange != 0
        ? (currentWeightChange / totalWeightChange).clamp(0.0, 1.0)
        : 0.0;

    final remainingWeight = targetWeight - currentWeight;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Weight Progress', style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildWeightLabel('Start', startWeight),
            _buildWeightLabel('Current', currentWeight),
            _buildWeightLabel('Target', targetWeight),
          ],
        ),
        const SizedBox(height: 8),
        LinearProgressIndicator(
          value: progress,
          backgroundColor: Colors.grey[300],
          valueColor: AlwaysStoppedAnimation<Color>(
            progress >= 1.0 ? Colors.green : Colors.blue,
          ),
        ),
        const SizedBox(height: 8),
        Consumer<WeightProvider>(
          builder: (context, weightProvider, child) {
            final displayRemaining = weightProvider.baseToDisplay(
              remainingWeight.abs(),
            );
            final unit = weightProvider.unit.name;
            return Text(
              remainingWeight.abs() < 0.1
                  ? 'Goal reached! 🎉'
                  : 'Remaining: ${displayRemaining.toStringAsFixed(1)} $unit',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: remainingWeight.abs() < 0.1 ? Colors.green : null,
              ),
            );
          },
        ),
      ],
    );
  }

  Widget _buildWeightLabel(String label, double weight) {
    return Column(
      children: [
        Text(label, style: Theme.of(context).textTheme.bodySmall),
        Consumer<WeightProvider>(
          builder: (context, weightProvider, child) {
            return Text(
              weightProvider.formatWeight(weight),
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
            );
          },
        ),
      ],
    );
  }

  Widget _buildCalorieProgress() {
    final target = widget.goal.dailyCalorieTarget;
    final average = _averageDailyCalories;
    final difference = average - target;
    final percentDiff = target > 0 ? (difference / target * 100) : 0.0;

    Color progressColor;
    if (percentDiff.abs() < 10) {
      progressColor = Colors.green; // Within 10% is good
    } else if (percentDiff.abs() < 20) {
      progressColor = Colors.orange; // Within 20% is okay
    } else {
      progressColor = Colors.red; // More than 20% off target
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text('Calorie Tracking', style: Theme.of(context).textTheme.titleSmall),
        const SizedBox(height: 8),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Daily Target',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                Text(
                  '$target cal',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  'Daily Average',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                Text(
                  '${average.toStringAsFixed(0)} cal',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                    color: progressColor,
                  ),
                ),
              ],
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Icon(
              difference > 0 ? Icons.arrow_upward : Icons.arrow_downward,
              color: progressColor,
              size: 16,
            ),
            const SizedBox(width: 4),
            Text(
              '${difference > 0 ? '+' : ''}${difference.toStringAsFixed(0)} cal (${percentDiff > 0 ? '+' : ''}${percentDiff.toStringAsFixed(1)}%)',
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(color: progressColor),
            ),
          ],
        ),
      ],
    );
  }
}
