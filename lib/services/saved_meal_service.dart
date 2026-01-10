import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../models/saved_meal.dart';
import '../models/meal_recommendation.dart';

class SavedMealService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final Uuid _uuid = const Uuid();

  /// Save a meal recommendation for future reference
  Future<SavedMeal> saveMeal(
    String userId,
    MealRecommendation recommendation, {
    bool isAiGenerated = false,
  }) async {
    final savedMeal = SavedMeal(
      id: _uuid.v4(),
      userId: userId,
      name: recommendation.name,
      description: recommendation.description,
      estimatedCalories: recommendation.estimatedCalories,
      mealType: recommendation.mealType,
      ingredients: recommendation.ingredients,
      savedAt: DateTime.now(),
      isAiGenerated: isAiGenerated,
      // Store full recommendation context if AI generated
      originalAiResponse: isAiGenerated
          ? {
              'name': recommendation.name,
              'description': recommendation.description,
              'estimatedCalories': recommendation.estimatedCalories,
              'mealType': recommendation.mealType,
              'ingredients': recommendation.ingredients,
            }
          : null,
    );

    await _firestore
        .collection('users')
        .doc(userId)
        .collection('saved_meals')
        .doc(savedMeal.id)
        .set(savedMeal.toMap());

    return savedMeal;
  }

  /// Get all saved meals for a user
  Future<List<SavedMeal>> getSavedMeals(String userId) async {
    final snapshot = await _firestore
        .collection('users')
        .doc(userId)
        .collection('saved_meals')
        .orderBy('savedAt', descending: true)
        .get();

    return snapshot.docs.map((doc) => SavedMeal.fromMap(doc.data())).toList();
  }

  /// Delete a saved meal
  Future<void> deleteSavedMeal(String userId, String mealId) async {
    await _firestore
        .collection('users')
        .doc(userId)
        .collection('saved_meals')
        .doc(mealId)
        .delete();
  }

  /// Check if a meal is already saved (by name)
  Future<bool> isMealSaved(String userId, String mealName) async {
    final snapshot = await _firestore
        .collection('users')
        .doc(userId)
        .collection('saved_meals')
        .where('name', isEqualTo: mealName)
        .limit(1)
        .get();

    return snapshot.docs.isNotEmpty;
  }

  /// Update the last used timestamp for a saved meal
  Future<void> updateLastUsed(String userId, String mealId) async {
    await _firestore
        .collection('users')
        .doc(userId)
        .collection('saved_meals')
        .doc(mealId)
        .update({'lastUsed': DateTime.now().millisecondsSinceEpoch});
  }
}
