import 'package:flutter/foundation.dart';
import '../models/meal_entry.dart';
import '../services/meal_service.dart';

/// Provider class for managing meal state
class MealProvider extends ChangeNotifier {
  final MealService _mealService = MealService();

  List<MealEntry> _meals = [];
  DateTime _selectedDate = DateTime.now();
  bool _isLoading = false;
  String? _errorMessage;

  /// Current list of meals for selected date
  List<MealEntry> get meals => _meals;

  /// Currently selected date
  DateTime get selectedDate => _selectedDate;

  /// Loading state indicator
  bool get isLoading => _isLoading;

  /// Error message, if any
  String? get errorMessage => _errorMessage;

  /// Total calories for the selected date
  double get totalCalories {
    return _meals.fold(0.0, (sum, meal) => sum + meal.calories);
  }

  /// Total protein for the selected date
  double get totalProtein {
    return _meals.fold(0.0, (sum, meal) => sum + (meal.protein ?? 0.0));
  }

  /// Total carbs for the selected date
  double get totalCarbs {
    return _meals.fold(0.0, (sum, meal) => sum + (meal.carbs ?? 0.0));
  }

  /// Total fat for the selected date
  double get totalFat {
    return _meals.fold(0.0, (sum, meal) => sum + (meal.fat ?? 0.0));
  }

  /// Get meals grouped by meal type
  Map<MealType, List<MealEntry>> get mealsByType {
    final Map<MealType, List<MealEntry>> grouped = {};

    for (final type in MealType.values) {
      grouped[type] = _meals.where((meal) => meal.mealType == type).toList();
    }

    return grouped;
  }

  /// Change the selected date and load meals for that date
  Future<void> changeDate(DateTime newDate, String userId) async {
    _selectedDate = DateTime(newDate.year, newDate.month, newDate.day);
    await loadMealsForDate(userId);
  }

  /// Load meals for the currently selected date
  Future<void> loadMealsForDate(String userId) async {
    _setLoading(true);
    _clearError();

    try {
      _meals = await _mealService.getMealsForDate(userId, _selectedDate);
      notifyListeners();
    } catch (e) {
      _setError('Failed to load meals: ${e.toString()}');
    } finally {
      _setLoading(false);
    }
  }

  /// Add a new meal entry with optimistic update
  Future<void> addMeal(MealEntry meal) async {
    // Optimistic update
    _meals.add(meal);
    notifyListeners();

    try {
      await _mealService.addMeal(meal);
    } catch (e) {
      // Rollback on error
      _meals.removeWhere((m) => m.id == meal.id);
      _setError('Failed to add meal: ${e.toString()}');
      notifyListeners();
    }
  }

  /// Update an existing meal entry
  Future<void> updateMeal(MealEntry updatedMeal) async {
    // Find and store the old meal for rollback
    final index = _meals.indexWhere((m) => m.id == updatedMeal.id);
    if (index == -1) {
      _setError('Meal not found');
      return;
    }

    final oldMeal = _meals[index];

    // Optimistic update
    _meals[index] = updatedMeal;
    notifyListeners();

    try {
      await _mealService.updateMeal(updatedMeal);
    } catch (e) {
      // Rollback on error
      _meals[index] = oldMeal;
      _setError('Failed to update meal: ${e.toString()}');
      notifyListeners();
    }
  }

  /// Delete a meal entry with optimistic update
  Future<void> deleteMeal(String userId, String mealId) async {
    // Find and store the meal for rollback
    final meal = _meals.firstWhere(
      (m) => m.id == mealId,
      orElse: () => throw Exception('Meal not found'),
    );
    final index = _meals.indexOf(meal);

    // Optimistic update
    _meals.removeAt(index);
    notifyListeners();

    try {
      await _mealService.deleteMeal(userId, mealId);
    } catch (e) {
      // Rollback on error
      _meals.insert(index, meal);
      _setError('Failed to delete meal: ${e.toString()}');
      notifyListeners();
    }
  }

  /// Get meal suggestions (frequent and recent meals)
  Future<Map<String, List<MealEntry>>> getMealSuggestions(
    String userId, {
    MealType? mealType,
  }) async {
    try {
      final frequent = await _mealService.getFrequentMeals(
        userId,
        5,
        mealType: mealType,
      );
      final recent = await _mealService.getRecentMeals(
        userId,
        5,
        mealType: mealType,
      );

      return {'frequent': frequent, 'recent': recent};
    } catch (e) {
      _setError('Failed to load suggestions: ${e.toString()}');
      return {'frequent': [], 'recent': []};
    }
  }

  /// Clear any error messages
  void clearError() {
    _clearError();
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }

  void _setError(String message) {
    _errorMessage = message;
    notifyListeners();
  }

  void _clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}
