import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../../models/meal_entry.dart';
import '../../providers/meal_provider.dart';
import '../../providers/auth_provider.dart';
import 'add_meal_screen.dart';

/// Screen for viewing and managing daily meal log
class DailyLogScreen extends StatefulWidget {
  const DailyLogScreen({super.key});

  @override
  State<DailyLogScreen> createState() => _DailyLogScreenState();
}

class _DailyLogScreenState extends State<DailyLogScreen> {
  @override
  void initState() {
    super.initState();
    // Load meals for today when screen initializes
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final authProvider = context.read<AuthProvider>();
      final mealProvider = context.read<MealProvider>();
      if (authProvider.user != null) {
        mealProvider.loadMealsForDate(authProvider.user!.uid);
      }
    });
  }

  Future<void> _selectDate(BuildContext context) async {
    final mealProvider = context.read<MealProvider>();
    final authProvider = context.read<AuthProvider>();

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: mealProvider.selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (picked != null && authProvider.user != null) {
      await mealProvider.changeDate(picked, authProvider.user!.uid);
    }
  }

  Future<void> _deleteMeal(String mealId) async {
    final authProvider = context.read<AuthProvider>();
    final mealProvider = context.read<MealProvider>();

    if (authProvider.user != null) {
      await mealProvider.deleteMeal(authProvider.user!.uid, mealId);

      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Meal deleted')));
      }
    }
  }

  Future<void> _navigateToAddMeal({MealEntry? mealToEdit}) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => AddMealScreen(mealToEdit: mealToEdit),
      ),
    );

    // Reload meals if a meal was added or edited
    if (result == true && mounted) {
      final authProvider = context.read<AuthProvider>();
      final mealProvider = context.read<MealProvider>();
      if (authProvider.user != null) {
        await mealProvider.loadMealsForDate(authProvider.user!.uid);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Meal Log'),
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_today),
            onPressed: () => _selectDate(context),
          ),
        ],
      ),
      body: Consumer<MealProvider>(
        builder: (context, mealProvider, child) {
          if (mealProvider.isLoading) {
            return const Center(child: CircularProgressIndicator());
          }

          if (mealProvider.errorMessage != null) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    mealProvider.errorMessage!,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: () {
                      final authProvider = context.read<AuthProvider>();
                      if (authProvider.user != null) {
                        mealProvider.loadMealsForDate(authProvider.user!.uid);
                      }
                    },
                    child: const Text('Retry'),
                  ),
                ],
              ),
            );
          }

          return Column(
            children: [
              // Date selector card
              Card(
                margin: const EdgeInsets.all(16),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        DateFormat.yMMMMd().format(mealProvider.selectedDate),
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      IconButton(
                        icon: const Icon(Icons.calendar_month),
                        onPressed: () => _selectDate(context),
                      ),
                    ],
                  ),
                ),
              ),

              // Daily totals card
              Card(
                margin: const EdgeInsets.symmetric(horizontal: 16),
                color: Theme.of(context).colorScheme.primaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Daily Totals',
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 8),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceAround,
                        children: [
                          _buildNutrientColumn(
                            'Calories',
                            mealProvider.totalCalories.toStringAsFixed(0),
                            'kcal',
                          ),
                          _buildNutrientColumn(
                            'Protein',
                            mealProvider.totalProtein.toStringAsFixed(1),
                            'g',
                          ),
                          _buildNutrientColumn(
                            'Carbs',
                            mealProvider.totalCarbs.toStringAsFixed(1),
                            'g',
                          ),
                          _buildNutrientColumn(
                            'Fat',
                            mealProvider.totalFat.toStringAsFixed(1),
                            'g',
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 16),

              // Meals list
              Expanded(
                child: mealProvider.meals.isEmpty
                    ? Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Icon(
                              Icons.restaurant_menu,
                              size: 64,
                              color: Theme.of(context).colorScheme.outline,
                            ),
                            const SizedBox(height: 16),
                            Text(
                              'No meals logged for this day',
                              style: Theme.of(context).textTheme.bodyLarge,
                            ),
                            const SizedBox(height: 8),
                            Text(
                              'Tap + to add a meal',
                              style: Theme.of(context).textTheme.bodyMedium
                                  ?.copyWith(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.outline,
                                  ),
                            ),
                          ],
                        ),
                      )
                    : ListView.builder(
                        itemCount: MealType.values.length,
                        itemBuilder: (context, index) {
                          final mealType = MealType.values[index];
                          final mealsOfType =
                              mealProvider.mealsByType[mealType] ?? [];

                          if (mealsOfType.isEmpty) {
                            return const SizedBox.shrink();
                          }

                          return _buildMealTypeSection(mealType, mealsOfType);
                        },
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'daily_log_fab',
        onPressed: () => _navigateToAddMeal(),
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildNutrientColumn(String label, String value, String unit) {
    return Column(
      children: [
        Text(
          label,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 4),
        RichText(
          text: TextSpan(
            style: Theme.of(
              context,
            ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            children: [
              TextSpan(text: value),
              TextSpan(
                text: ' $unit',
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildMealTypeSection(MealType mealType, List<MealEntry> meals) {
    final mealTypeNames = {
      MealType.breakfast: 'Breakfast',
      MealType.lunch: 'Lunch',
      MealType.dinner: 'Dinner',
      MealType.snack: 'Snacks',
    };

    final totalCalories = meals.fold(0.0, (sum, meal) => sum + meal.calories);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                mealTypeNames[mealType] ?? '',
                style: Theme.of(
                  context,
                ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
              ),
              Text(
                '${totalCalories.toStringAsFixed(0)} kcal',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Theme.of(context).colorScheme.primary,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
        ...meals.map((meal) => _buildMealTile(meal)),
        const Divider(),
      ],
    );
  }

  Widget _buildMealTile(MealEntry meal) {
    return Dismissible(
      key: Key(meal.id),
      direction: DismissDirection.endToStart,
      background: Container(
        alignment: Alignment.centerRight,
        padding: const EdgeInsets.only(right: 16),
        color: Theme.of(context).colorScheme.error,
        child: const Icon(Icons.delete, color: Colors.white),
      ),
      confirmDismiss: (direction) async {
        return await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Delete Meal'),
            content: Text('Are you sure you want to delete "${meal.name}"?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancel'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Delete'),
              ),
            ],
          ),
        );
      },
      onDismissed: (direction) => _deleteMeal(meal.id),
      child: ListTile(
        title: Text(meal.name),
        subtitle: meal.protein != null || meal.carbs != null || meal.fat != null
            ? Text(
                'P: ${meal.protein?.toStringAsFixed(1) ?? '-'}g • '
                'C: ${meal.carbs?.toStringAsFixed(1) ?? '-'}g • '
                'F: ${meal.fat?.toStringAsFixed(1) ?? '-'}g',
              )
            : null,
        trailing: Text(
          '${meal.calories.toStringAsFixed(0)} kcal',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        onTap: () => _navigateToAddMeal(mealToEdit: meal),
      ),
    );
  }
}
