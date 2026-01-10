import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../models/meal_entry.dart';
import '../../models/weight_entry.dart';
import '../../models/workout_entry.dart';
import '../../models/goal.dart';
import '../../services/meal_service.dart';
import '../../services/weight_service.dart';
import '../../services/workout_service.dart';
import '../../services/goal_service.dart';
import '../../utils/router.dart';
import '../../providers/weight_provider.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';

/// Home dashboard screen showing daily summary and quick actions
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  final MealService _mealService = MealService();
  final WeightService _weightService = WeightService();
  final WorkoutService _workoutService = WorkoutService();
  final GoalService _goalService = GoalService();

  List<MealEntry> _todayMeals = [];
  WeightEntry? _latestWeight;
  List<WorkoutEntry> _recentWorkouts = [];
  Goal? _activeGoal;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadDashboardData();
  }

  Future<void> _loadDashboardData() async {
    setState(() => _isLoading = true);

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      setState(() => _isLoading = false);
      return;
    }

    try {
      final today = DateTime.now();
      final startOfWeek = today.subtract(Duration(days: 7));

      // Load all data in parallel
      final results = await Future.wait([
        _mealService.getMealsForDate(user.uid, today),
        _weightService.getLatestWeight(user.uid),
        _workoutService.getWorkoutsForDateRange(user.uid, startOfWeek, today),
        _goalService.getActiveGoal(user.uid),
      ]);

      setState(() {
        _todayMeals = results[0] as List<MealEntry>;
        _latestWeight = results[1] as WeightEntry?;
        _recentWorkouts = (results[2] as List<WorkoutEntry>).take(3).toList();
        _activeGoal = results[3] as Goal?;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error loading dashboard: $e')));
      }
    }
  }

  double get _totalCaloriesToday {
    return _todayMeals.fold(0.0, (sum, meal) => sum + meal.calories);
  }

  double get _totalProtein {
    return _todayMeals.fold(0.0, (sum, meal) => sum + (meal.protein ?? 0));
  }

  double get _totalCarbs {
    return _todayMeals.fold(0.0, (sum, meal) => sum + (meal.carbs ?? 0));
  }

  double get _totalFat {
    return _todayMeals.fold(0.0, (sum, meal) => sum + (meal.fat ?? 0));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Calorie Tracker'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadDashboardData,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : RefreshIndicator(
              onRefresh: _loadDashboardData,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    _buildTodaySummaryCard(),
                    const SizedBox(height: 16),
                    _buildQuickActionsCard(),
                    const SizedBox(height: 16),
                    _buildGoalProgressCard(),
                    const SizedBox(height: 16),
                    _buildRecentActivityCard(),
                    const SizedBox(height: 16),
                    _buildAIInsightsCard(),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildTodaySummaryCard() {
    final targetCalories = _activeGoal?.dailyCalorieTarget ?? 2000;
    final progress = (_totalCaloriesToday / targetCalories).clamp(0.0, 1.0);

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
                  "Today's Summary",
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                Text(
                  DateFormat('MMM d').format(DateTime.now()),
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ],
            ),
            const SizedBox(height: 16),
            // Calorie Progress Circle
            Center(
              child: SizedBox(
                width: 160,
                height: 160,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    SizedBox(
                      width: 160,
                      height: 160,
                      child: CircularProgressIndicator(
                        value: progress,
                        strokeWidth: 12,
                        backgroundColor: Theme.of(
                          context,
                        ).colorScheme.surfaceVariant,
                        color: progress > 1.0
                            ? Colors.red
                            : Theme.of(context).colorScheme.primary,
                      ),
                    ),
                    Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '${_totalCaloriesToday.toInt()}',
                          style: Theme.of(context).textTheme.headlineMedium
                              ?.copyWith(fontWeight: FontWeight.bold),
                        ),
                        Text(
                          'of $targetCalories cal',
                          style: Theme.of(context).textTheme.bodyMedium,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            // Macro Breakdown
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _buildMacroItem(
                  'Protein',
                  _totalProtein.toInt(),
                  'g',
                  Colors.blue,
                ),
                _buildMacroItem(
                  'Carbs',
                  _totalCarbs.toInt(),
                  'g',
                  Colors.orange,
                ),
                _buildMacroItem('Fat', _totalFat.toInt(), 'g', Colors.purple),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMacroItem(String label, int value, String unit, Color color) {
    return Column(
      children: [
        Text(
          label,
          style: TextStyle(
            color: Theme.of(context).colorScheme.onSurfaceVariant,
            fontSize: 12,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          '$value$unit',
          style: TextStyle(
            color: color,
            fontSize: 18,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  Widget _buildQuickActionsCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Quick Actions',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                Expanded(
                  child: _buildQuickActionButton(
                    icon: Icons.restaurant,
                    label: 'Add Meal',
                    onTap: () async {
                      await NavigationHelper.navigateTo(
                        context,
                        AppRouter.addMeal,
                      );
                      _loadDashboardData();
                    },
                  ),
                ),
                Expanded(
                  child: _buildQuickActionButton(
                    icon: Icons.monitor_weight,
                    label: 'Log Weight',
                    onTap: () async {
                      await NavigationHelper.navigateTo(
                        context,
                        AppRouter.addWeight,
                      );
                      _loadDashboardData();
                    },
                  ),
                ),
                Expanded(
                  child: _buildQuickActionButton(
                    icon: Icons.fitness_center,
                    label: 'Log Workout',
                    onTap: () async {
                      await NavigationHelper.navigateTo(
                        context,
                        AppRouter.addWorkout,
                      );
                      _loadDashboardData();
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuickActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Icon(
                icon,
                size: 32,
                color: Theme.of(context).colorScheme.onPrimaryContainer,
              ),
            ),
            const SizedBox(height: 8),
            Text(label, style: Theme.of(context).textTheme.labelMedium),
          ],
        ),
      ),
    );
  }

  Widget _buildGoalProgressCard() {
    if (_activeGoal == null) {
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
              Center(
                child: Column(
                  children: [
                    Icon(
                      Icons.flag_outlined,
                      size: 48,
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    const SizedBox(height: 8),
                    const Text('No active goal set'),
                    const SizedBox(height: 8),
                    FilledButton.tonal(
                      onPressed: () {
                        NavigationHelper.navigateTo(context, AppRouter.goals);
                      },
                      child: const Text('Set a Goal'),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }

    final daysElapsed = DateTime.now()
        .difference(_activeGoal!.startDate)
        .inDays;
    final daysRemaining = _activeGoal!.targetDate != null
        ? _activeGoal!.targetDate!.difference(DateTime.now()).inDays
        : null;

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
                  'Goal Progress',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                IconButton(
                  icon: const Icon(Icons.edit),
                  onPressed: () {
                    NavigationHelper.navigateTo(context, AppRouter.goals);
                  },
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Icon(
                  _activeGoal!.goalType == GoalType.weightLoss
                      ? Icons.trending_down
                      : _activeGoal!.goalType == GoalType.weightGain
                      ? Icons.trending_up
                      : Icons.trending_flat,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  _getGoalTypeLabel(_activeGoal!.goalType),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              'Target: ${_activeGoal!.dailyCalorieTarget} cal/day',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
            if (_activeGoal!.targetWeight != null) ...[
              const SizedBox(height: 4),
              Consumer<WeightProvider>(
                builder: (context, weightProvider, child) {
                  return Text(
                    'Target Weight: ${weightProvider.formatWeight(_activeGoal!.targetWeight!)}',
                    style: Theme.of(context).textTheme.bodyMedium,
                  );
                },
              ),
            ],
            if (_latestWeight != null) ...[
              const SizedBox(height: 4),
              Consumer<WeightProvider>(
                builder: (context, weightProvider, child) {
                  return Text(
                    'Current Weight: ${weightProvider.formatWeight(_latestWeight!.weight)}',
                    style: Theme.of(context).textTheme.bodyMedium,
                  );
                },
              ),
            ],
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Day $daysElapsed',
                  style: Theme.of(context).textTheme.bodySmall,
                ),
                if (daysRemaining != null)
                  Text(
                    '$daysRemaining days remaining',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _getGoalTypeLabel(GoalType type) {
    switch (type) {
      case GoalType.weightLoss:
        return 'Weight Loss';
      case GoalType.weightGain:
        return 'Weight Gain';
      case GoalType.maintenance:
        return 'Maintenance';
    }
  }

  Widget _buildRecentActivityCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Recent Activity',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            if (_todayMeals.isEmpty &&
                _latestWeight == null &&
                _recentWorkouts.isEmpty)
              const Center(
                child: Padding(
                  padding: EdgeInsets.all(16.0),
                  child: Text('No recent activity'),
                ),
              )
            else ...[
              if (_todayMeals.isNotEmpty) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Recent Meals',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    TextButton(
                      onPressed: () async {
                        await Navigator.pushNamed(context, '/meals/all');
                        _loadDashboardData();
                      },
                      child: const Text('View All'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ..._todayMeals.take(3).map((meal) => _buildMealItem(meal)),
                const SizedBox(height: 12),
              ],
              if (_latestWeight != null) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Latest Weight',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    TextButton(
                      onPressed: () async {
                        await Navigator.pushNamed(context, '/weight/all');
                        _loadDashboardData();
                      },
                      child: const Text('View All'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                _buildWeightItem(_latestWeight!),
                const SizedBox(height: 12),
              ],
              if (_recentWorkouts.isNotEmpty) ...[
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Text(
                      'Recent Workouts',
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    TextButton(
                      onPressed: () async {
                        await Navigator.pushNamed(context, '/workouts/all');
                        _loadDashboardData();
                      },
                      child: const Text('View All'),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                ..._recentWorkouts.map((workout) => _buildWorkoutItem(workout)),
              ],
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildMealItem(MealEntry meal) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(
            _getMealTypeIcon(meal.mealType),
            size: 20,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(meal.name, style: Theme.of(context).textTheme.bodyMedium),
                Text(
                  _getMealTypeLabel(meal.mealType),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '${meal.calories.toInt()} cal',
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  IconData _getMealTypeIcon(MealType type) {
    switch (type) {
      case MealType.breakfast:
        return Icons.free_breakfast;
      case MealType.lunch:
        return Icons.lunch_dining;
      case MealType.dinner:
        return Icons.dinner_dining;
      case MealType.snack:
        return Icons.cookie;
    }
  }

  String _getMealTypeLabel(MealType type) {
    switch (type) {
      case MealType.breakfast:
        return 'Breakfast';
      case MealType.lunch:
        return 'Lunch';
      case MealType.dinner:
        return 'Dinner';
      case MealType.snack:
        return 'Snack';
    }
  }

  Widget _buildWeightItem(WeightEntry weight) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(
            Icons.monitor_weight,
            size: 20,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              DateFormat('MMM d, yyyy').format(weight.date),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          Consumer<WeightProvider>(
            builder: (context, weightProvider, child) {
              return Text(
                weightProvider.formatWeight(weight.weight),
                style: Theme.of(
                  context,
                ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildWorkoutItem(WorkoutEntry workout) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Icon(
            Icons.fitness_center,
            size: 20,
            color: Theme.of(context).colorScheme.primary,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  workout.name,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                Text(
                  DateFormat('MMM d').format(workout.date),
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Text(
            '${workout.duration} min',
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }

  Widget _buildAIInsightsCard() {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(
                  Icons.auto_awesome,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'AI Insights',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
              ],
            ),
            const SizedBox(height: 16),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.restaurant,
                  color: Theme.of(context).colorScheme.onSecondaryContainer,
                ),
              ),
              title: const Text('Meal Recommendations'),
              subtitle: const Text('Get personalized meal suggestions'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                NavigationHelper.navigateTo(
                  context,
                  AppRouter.aiRecommendations,
                );
              },
            ),
            const Divider(),
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.tertiaryContainer,
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(
                  Icons.analytics,
                  color: Theme.of(context).colorScheme.onTertiaryContainer,
                ),
              ),
              title: const Text('Habits Analysis'),
              subtitle: const Text('Analyze your eating patterns'),
              trailing: const Icon(Icons.chevron_right),
              onTap: () {
                NavigationHelper.navigateTo(context, AppRouter.aiAnalysis);
              },
            ),
          ],
        ),
      ),
    );
  }
}
