import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/meal_entry.dart';
import '../providers/meal_provider.dart';
import '../providers/auth_provider.dart';

/// Widget for displaying meal suggestions (frequent and recent meals)
class MealSuggestionsWidget extends StatefulWidget {
  final Function(MealEntry) onMealSelected;
  final Function(MealEntry)? onAddToBatch;
  final MealType? mealType;

  const MealSuggestionsWidget({
    super.key,
    required this.onMealSelected,
    this.onAddToBatch,
    this.mealType,
  });

  @override
  State<MealSuggestionsWidget> createState() => _MealSuggestionsWidgetState();
}

class _MealSuggestionsWidgetState extends State<MealSuggestionsWidget> {
  bool _isLoading = true;
  Map<String, List<MealEntry>> _suggestions = {};
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadSuggestions();
  }

  @override
  void didUpdateWidget(MealSuggestionsWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.mealType != widget.mealType) {
      _loadSuggestions();
    }
  }

  Future<void> _loadSuggestions() async {
    final authProvider = context.read<AuthProvider>();
    final mealProvider = context.read<MealProvider>();

    if (authProvider.user == null) {
      if (mounted) {
        setState(() {
          _isLoading = false;
          _errorMessage = 'User not authenticated';
        });
      }
      return;
    }

    if (mounted) {
      setState(() {
        _isLoading = true;
        _errorMessage = null;
      });
    }

    try {
      final suggestions = await mealProvider.getMealSuggestions(
        authProvider.user!.uid,
        mealType: widget.mealType,
      );

      if (mounted) {
        setState(() {
          _suggestions = suggestions;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _errorMessage = 'Failed to load suggestions';
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.error_outline,
              size: 64,
              color: Theme.of(context).colorScheme.error,
            ),
            const SizedBox(height: 16),
            Text(
              _errorMessage!,
              style: TextStyle(color: Theme.of(context).colorScheme.error),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: _loadSuggestions,
              child: const Text('Retry'),
            ),
          ],
        ),
      );
    }

    final frequentMeals = _suggestions['frequent'] ?? [];
    final recentMeals = _suggestions['recent'] ?? [];

    if (frequentMeals.isEmpty && recentMeals.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.restaurant,
              size: 64,
              color: Theme.of(context).colorScheme.outline,
            ),
            const SizedBox(height: 16),
            Text(
              'No meal suggestions yet',
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 8),
            Text(
              'Start logging meals to see suggestions',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.outline,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      );
    }

    return ListView(
      children: [
        if (frequentMeals.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(Icons.star, color: Theme.of(context).colorScheme.primary),
                const SizedBox(width: 8),
                Text(
                  'Frequently Eaten',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          ...frequentMeals.map((meal) => _buildMealSuggestionTile(meal)),
          const SizedBox(height: 16),
        ],
        if (recentMeals.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Icon(
                  Icons.history,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Recent Meals',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          ...recentMeals.map((meal) => _buildMealSuggestionTile(meal)),
        ],
      ],
    );
  }

  Widget _buildMealSuggestionTile(MealEntry meal) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Column(
        children: [
          ListTile(
            leading: CircleAvatar(
              backgroundColor: Theme.of(context).colorScheme.primaryContainer,
              child: Icon(
                _getMealTypeIcon(meal.mealType),
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
            title: Text(
              meal.name,
              style: const TextStyle(fontWeight: FontWeight.w500),
            ),
            subtitle: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 4),
                Text('${meal.calories.toStringAsFixed(0)} kcal'),
                if (meal.protein != null ||
                    meal.carbs != null ||
                    meal.fat != null)
                  Text(
                    'P: ${meal.protein?.toStringAsFixed(1) ?? '-'}g • '
                    'C: ${meal.carbs?.toStringAsFixed(1) ?? '-'}g • '
                    'F: ${meal.fat?.toStringAsFixed(1) ?? '-'}g',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
              ],
            ),
            trailing: PopupMenuButton<String>(
              onSelected: (value) {
                if (value == 'customize') {
                  widget.onMealSelected(meal);
                }
              },
              itemBuilder: (context) => [
                const PopupMenuItem(
                  value: 'customize',
                  child: Row(
                    children: [
                      Icon(Icons.edit, size: 20),
                      SizedBox(width: 8),
                      Text('Customize'),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: widget.onAddToBatch != null
                    ? () => widget.onAddToBatch!(meal)
                    : null,
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Add to Batch'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  IconData _getMealTypeIcon(MealType type) {
    switch (type) {
      case MealType.breakfast:
        return Icons.breakfast_dining;
      case MealType.lunch:
        return Icons.lunch_dining;
      case MealType.dinner:
        return Icons.dinner_dining;
      case MealType.snack:
        return Icons.cookie;
    }
  }
}
