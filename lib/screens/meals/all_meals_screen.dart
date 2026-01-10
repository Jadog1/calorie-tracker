import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:intl/intl.dart';
import '../../models/meal_entry.dart';
import '../../services/meal_service.dart';
import 'add_meal_screen.dart';

class AllMealsScreen extends StatefulWidget {
  const AllMealsScreen({super.key});

  @override
  State<AllMealsScreen> createState() => _AllMealsScreenState();
}

class _AllMealsScreenState extends State<AllMealsScreen> {
  final MealService _mealService = MealService();
  List<MealEntry> _meals = [];
  bool _isLoading = true;
  DateTime _selectedStartDate = DateTime.now().subtract(
    const Duration(days: 30),
  );
  DateTime _selectedEndDate = DateTime.now();
  MealType? _filterMealType;

  @override
  void initState() {
    super.initState();
    _loadMeals();
  }

  Future<void> _loadMeals() async {
    setState(() => _isLoading = true);

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      setState(() => _isLoading = false);
      return;
    }

    try {
      final meals = await _mealService.getMealsForDateRange(
        user.uid,
        _selectedStartDate,
        _selectedEndDate,
      );

      setState(() {
        // Apply meal type filter if set
        _meals = _filterMealType != null
            ? meals.where((meal) => meal.mealType == _filterMealType).toList()
            : meals;
        // Sort by date descending (most recent first)
        _meals.sort((a, b) => b.date.compareTo(a.date));
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error loading meals: $e')));
      }
    }
  }

  Future<void> _deleteMeal(MealEntry meal) async {
    final confirmed = await showDialog<bool>(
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
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await _mealService.deleteMeal(
          FirebaseAuth.instance.currentUser!.uid,
          meal.id,
        );
        _loadMeals();
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Meal deleted')));
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Error deleting meal: $e')));
        }
      }
    }
  }

  Future<void> _editMeal(MealEntry meal) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => AddMealScreen(mealToEdit: meal)),
    );

    if (result == true) {
      _loadMeals();
    }
  }

  void _showFilterDialog() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Filter Meals'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Meal Type:',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            RadioListTile<MealType?>(
              title: const Text('All'),
              value: null,
              groupValue: _filterMealType,
              onChanged: (value) {
                setState(() => _filterMealType = value);
                Navigator.pop(context);
                _loadMeals();
              },
            ),
            RadioListTile<MealType?>(
              title: const Text('Breakfast'),
              value: MealType.breakfast,
              groupValue: _filterMealType,
              onChanged: (value) {
                setState(() => _filterMealType = value);
                Navigator.pop(context);
                _loadMeals();
              },
            ),
            RadioListTile<MealType?>(
              title: const Text('Lunch'),
              value: MealType.lunch,
              groupValue: _filterMealType,
              onChanged: (value) {
                setState(() => _filterMealType = value);
                Navigator.pop(context);
                _loadMeals();
              },
            ),
            RadioListTile<MealType?>(
              title: const Text('Dinner'),
              value: MealType.dinner,
              groupValue: _filterMealType,
              onChanged: (value) {
                setState(() => _filterMealType = value);
                Navigator.pop(context);
                _loadMeals();
              },
            ),
            RadioListTile<MealType?>(
              title: const Text('Snack'),
              value: MealType.snack,
              groupValue: _filterMealType,
              onChanged: (value) {
                setState(() => _filterMealType = value);
                Navigator.pop(context);
                _loadMeals();
              },
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _showDateRangePicker() async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
      initialDateRange: DateTimeRange(
        start: _selectedStartDate,
        end: _selectedEndDate,
      ),
    );

    if (picked != null) {
      setState(() {
        _selectedStartDate = picked.start;
        _selectedEndDate = picked.end;
      });
      _loadMeals();
    }
  }

  @override
  Widget build(BuildContext context) {
    final totalCalories = _meals.fold<double>(
      0,
      (sum, meal) => sum + meal.calories,
    );
    final totalProtein = _meals.fold<double>(
      0,
      (sum, meal) => sum + (meal.protein ?? 0),
    );
    final totalCarbs = _meals.fold<double>(
      0,
      (sum, meal) => sum + (meal.carbs ?? 0),
    );
    final totalFat = _meals.fold<double>(
      0,
      (sum, meal) => sum + (meal.fat ?? 0),
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('All Meals'),
        actions: [
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: _showFilterDialog,
            tooltip: 'Filter',
          ),
          IconButton(
            icon: const Icon(Icons.date_range),
            onPressed: _showDateRangePicker,
            tooltip: 'Date Range',
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadMeals,
            tooltip: 'Refresh',
          ),
        ],
      ),
      body: Column(
        children: [
          // Summary card
          Card(
            margin: const EdgeInsets.all(16),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        'Summary',
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        '${DateFormat('MMM d').format(_selectedStartDate)} - ${DateFormat('MMM d').format(_selectedEndDate)}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildSummaryItem(
                        'Total',
                        '${totalCalories.toInt()} cal',
                        Colors.green,
                      ),
                      _buildSummaryItem(
                        'Protein',
                        '${totalProtein.toInt()}g',
                        Colors.blue,
                      ),
                      _buildSummaryItem(
                        'Carbs',
                        '${totalCarbs.toInt()}g',
                        Colors.orange,
                      ),
                      _buildSummaryItem(
                        'Fat',
                        '${totalFat.toInt()}g',
                        Colors.purple,
                      ),
                    ],
                  ),
                  if (_filterMealType != null) ...[
                    const SizedBox(height: 8),
                    Chip(
                      label: Text(
                        'Filter: ${_getMealTypeLabel(_filterMealType!)}',
                      ),
                      onDeleted: () {
                        setState(() => _filterMealType = null);
                        _loadMeals();
                      },
                    ),
                  ],
                ],
              ),
            ),
          ),

          // Meals list
          Expanded(
            child: _isLoading
                ? const Center(child: CircularProgressIndicator())
                : _meals.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.restaurant_outlined,
                          size: 64,
                          color: Theme.of(context).colorScheme.onSurfaceVariant,
                        ),
                        const SizedBox(height: 16),
                        Text(
                          'No meals found',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Try adjusting your filters or date range',
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  )
                : RefreshIndicator(
                    onRefresh: _loadMeals,
                    child: ListView.builder(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      itemCount: _meals.length,
                      itemBuilder: (context, index) {
                        final meal = _meals[index];
                        final isNewDay =
                            index == 0 ||
                            !_isSameDay(meal.date, _meals[index - 1].date);

                        return Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            if (isNewDay) ...[
                              Padding(
                                padding: const EdgeInsets.only(
                                  top: 16,
                                  bottom: 8,
                                ),
                                child: Text(
                                  DateFormat(
                                    'EEEE, MMM d, yyyy',
                                  ).format(meal.date),
                                  style: Theme.of(context).textTheme.titleSmall
                                      ?.copyWith(
                                        color: Theme.of(
                                          context,
                                        ).colorScheme.primary,
                                        fontWeight: FontWeight.bold,
                                      ),
                                ),
                              ),
                            ],
                            Card(
                              child: ListTile(
                                leading: CircleAvatar(
                                  backgroundColor: Theme.of(
                                    context,
                                  ).colorScheme.primaryContainer,
                                  child: Icon(
                                    _getMealTypeIcon(meal.mealType),
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.onPrimaryContainer,
                                  ),
                                ),
                                title: Text(meal.name),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(_getMealTypeLabel(meal.mealType)),
                                    if (meal.protein != null ||
                                        meal.carbs != null ||
                                        meal.fat != null)
                                      Text(
                                        'P: ${meal.protein?.toInt() ?? '-'}g  '
                                        'C: ${meal.carbs?.toInt() ?? '-'}g  '
                                        'F: ${meal.fat?.toInt() ?? '-'}g',
                                        style: Theme.of(
                                          context,
                                        ).textTheme.bodySmall,
                                      ),
                                  ],
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        Text(
                                          '${meal.calories.toInt()}',
                                          style: Theme.of(context)
                                              .textTheme
                                              .titleMedium
                                              ?.copyWith(
                                                fontWeight: FontWeight.bold,
                                              ),
                                        ),
                                        Text(
                                          'cal',
                                          style: Theme.of(
                                            context,
                                          ).textTheme.bodySmall,
                                        ),
                                      ],
                                    ),
                                    PopupMenuButton<String>(
                                      onSelected: (value) {
                                        if (value == 'edit') {
                                          _editMeal(meal);
                                        } else if (value == 'delete') {
                                          _deleteMeal(meal);
                                        }
                                      },
                                      itemBuilder: (context) => [
                                        const PopupMenuItem(
                                          value: 'edit',
                                          child: Row(
                                            children: [
                                              Icon(Icons.edit),
                                              SizedBox(width: 8),
                                              Text('Edit'),
                                            ],
                                          ),
                                        ),
                                        const PopupMenuItem(
                                          value: 'delete',
                                          child: Row(
                                            children: [
                                              Icon(
                                                Icons.delete,
                                                color: Colors.red,
                                              ),
                                              SizedBox(width: 8),
                                              Text(
                                                'Delete',
                                                style: TextStyle(
                                                  color: Colors.red,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ],
                        );
                      },
                    ),
                  ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'all_meals_fab',
        onPressed: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const AddMealScreen()),
          );
          if (result == true) {
            _loadMeals();
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget _buildSummaryItem(String label, String value, Color color) {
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
          value,
          style: TextStyle(
            color: color,
            fontSize: 16,
            fontWeight: FontWeight.bold,
          ),
        ),
      ],
    );
  }

  bool _isSameDay(DateTime a, DateTime b) {
    return a.year == b.year && a.month == b.month && a.day == b.day;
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
}
