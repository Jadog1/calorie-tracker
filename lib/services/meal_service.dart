import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/meal_entry.dart';

class MealService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Add a new meal entry
  Future<void> addMeal(MealEntry meal) async {
    await _firestore
        .collection('users')
        .doc(meal.userId)
        .collection('meals')
        .doc(meal.id)
        .set(meal.toMap());
  }

  /// Update an existing meal entry
  Future<void> updateMeal(MealEntry meal) async {
    await _firestore
        .collection('users')
        .doc(meal.userId)
        .collection('meals')
        .doc(meal.id)
        .update(meal.toMap());
  }

  /// Delete a meal entry
  Future<void> deleteMeal(String userId, String mealId) async {
    await _firestore
        .collection('users')
        .doc(userId)
        .collection('meals')
        .doc(mealId)
        .delete();
  }

  /// Get all meals for a specific date
  Future<List<MealEntry>> getMealsForDate(String userId, DateTime date) async {
    // Get start and end of day
    final startOfDay = DateTime(date.year, date.month, date.day);
    final endOfDay = DateTime(date.year, date.month, date.day, 23, 59, 59);

    final snapshot = await _firestore
        .collection('users')
        .doc(userId)
        .collection('meals')
        .where(
          'date',
          isGreaterThanOrEqualTo: startOfDay.millisecondsSinceEpoch,
        )
        .where('date', isLessThanOrEqualTo: endOfDay.millisecondsSinceEpoch)
        .orderBy('date')
        .get();

    return snapshot.docs.map((doc) => MealEntry.fromMap(doc.data())).toList();
  }

  /// Get meals for a date range
  Future<List<MealEntry>> getMealsForDateRange(
    String userId,
    DateTime start,
    DateTime end,
  ) async {
    final snapshot = await _firestore
        .collection('users')
        .doc(userId)
        .collection('meals')
        .where('date', isGreaterThanOrEqualTo: start.millisecondsSinceEpoch)
        .where('date', isLessThanOrEqualTo: end.millisecondsSinceEpoch)
        .orderBy('date')
        .get();

    return snapshot.docs.map((doc) => MealEntry.fromMap(doc.data())).toList();
  }

  /// Get recent meals (for suggestions)
  Future<List<MealEntry>> getRecentMeals(
    String userId,
    int limit, {
    MealType? mealType,
  }) async {
    // We fetch more items to allow for filtering in memory
    // This avoids needing a composite index for mealType + createdAt
    final fetchLimit = mealType != null ? limit * 10 : limit;

    final snapshot = await _firestore
        .collection('users')
        .doc(userId)
        .collection('meals')
        .orderBy('createdAt', descending: true)
        .limit(fetchLimit)
        .get();

    var meals = snapshot.docs
        .map((doc) => MealEntry.fromMap(doc.data()))
        .toList();

    if (mealType != null) {
      meals = meals.where((meal) => meal.mealType == mealType).toList();
    }

    return meals.take(limit).toList();
  }

  /// Get frequently eaten meals (for auto-suggest)
  /// Returns the most common meals by name
  Future<List<MealEntry>> getFrequentMeals(
    String userId,
    int limit, {
    MealType? mealType,
  }) async {
    // Get recent meals to analyze
    final snapshot = await _firestore
        .collection('users')
        .doc(userId)
        .collection('meals')
        .orderBy('createdAt', descending: true)
        .limit(100)
        .get();

    var meals = snapshot.docs
        .map((doc) => MealEntry.fromMap(doc.data()))
        .toList();

    // Filter by meal type if provided
    if (mealType != null) {
      meals = meals.where((meal) => meal.mealType == mealType).toList();
    }

    // Count frequency of each meal name
    final Map<String, int> mealFrequency = {};
    final Map<String, MealEntry> mealsByName = {};

    for (var meal in meals) {
      mealFrequency[meal.name] = (mealFrequency[meal.name] ?? 0) + 1;
      mealsByName[meal.name] = meal;
    }

    // Sort by frequency and get top meals
    final sortedMeals = mealFrequency.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return sortedMeals
        .take(limit)
        .map((entry) => mealsByName[entry.key]!)
        .toList();
  }
}
