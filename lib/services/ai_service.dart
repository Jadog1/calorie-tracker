import 'dart:convert';
import 'package:firebase_ai/firebase_ai.dart';
import '../models/meal_recommendation.dart';
import '../models/habits_analysis.dart';
import '../models/user_profile.dart';
import '../models/goal.dart';
import '../models/meal_entry.dart';
import '../models/weight_entry.dart';
import '../models/workout_entry.dart';

class AIService {
  late final GenerativeModel _model;

  AIService() {
    // Firebase AI Logic automatically handles API key security
    _model = FirebaseAI.googleAI().generativeModel(
      model: 'gemini-3-flash-preview',
    );
  }

  /// Get meal recommendations based on user profile and goals
  Future<List<MealRecommendation>> getMealRecommendations(
    UserProfile userProfile,
    Goal? goal,
    List<MealEntry> recentMeals,
  ) async {
    try {
      // Build prompt
      final prompt = _buildMealRecommendationPrompt(
        userProfile,
        goal,
        recentMeals,
      );

      // Generate content
      final response = await _model.generateContent([Content.text(prompt)]);
      final text = response.text;

      if (text == null || text.isEmpty) {
        throw Exception('Empty response from AI');
      }

      // Parse JSON response
      final jsonText = _extractJson(text);
      final jsonResponse = json.decode(jsonText);

      if (jsonResponse is! Map<String, dynamic>) {
        throw Exception('Invalid JSON structure');
      }

      final recommendations = jsonResponse['recommendations'] as List<dynamic>;
      return recommendations
          .map((r) => MealRecommendation.fromJson(r as Map<String, dynamic>))
          .toList();
    } catch (e) {
      throw Exception('Failed to get meal recommendations: $e');
    }
  }

  /// Analyze eating habits over a time range
  Future<HabitsAnalysis> analyzeEatingHabits(
    List<MealEntry> meals,
    List<WeightEntry> weights,
    List<WorkoutEntry> workouts,
    DateTime startDate,
    DateTime endDate,
  ) async {
    try {
      // Build prompt
      final prompt = _buildHabitsAnalysisPrompt(
        meals,
        weights,
        workouts,
        startDate,
        endDate,
      );

      // Generate content
      final response = await _model.generateContent([Content.text(prompt)]);
      final text = response.text;

      if (text == null || text.isEmpty) {
        throw Exception('Empty response from AI');
      }

      // Parse JSON response
      final jsonText = _extractJson(text);
      final jsonResponse = json.decode(jsonText);

      if (jsonResponse is! Map<String, dynamic>) {
        throw Exception('Invalid JSON structure');
      }

      return HabitsAnalysis.fromJson(jsonResponse);
    } catch (e) {
      throw Exception('Failed to analyze eating habits: $e');
    }
  }

  String _buildMealRecommendationPrompt(
    UserProfile userProfile,
    Goal? goal,
    List<MealEntry> recentMeals,
  ) {
    final buffer = StringBuffer();
    buffer.writeln('You are a nutrition assistant for a calorie tracking app.');
    buffer.writeln(
      'Generate 5 meal recommendations for the user based on the following information:',
    );
    buffer.writeln();

    // User profile
    buffer.writeln('User Profile:');
    buffer.writeln('- Activity Level: ${userProfile.activityLevel.name}');
    if (userProfile.dietaryRestrictions.isNotEmpty) {
      buffer.writeln(
        '- Dietary Restrictions: ${userProfile.dietaryRestrictions.join(", ")}',
      );
    }
    if (userProfile.ingredientPreferences.isNotEmpty) {
      buffer.writeln(
        '- Ingredient Preferences: ${userProfile.ingredientPreferences.join(", ")}',
      );
    }
    if (userProfile.customDescription != null &&
        userProfile.customDescription!.isNotEmpty) {
      buffer.writeln('- Additional Info: ${userProfile.customDescription}');
    }
    buffer.writeln();

    // Goal information
    if (goal != null) {
      buffer.writeln('Current Goal:');
      buffer.writeln('- Goal Type: ${goal.goalType.name}');
      buffer.writeln('- Daily Calorie Target: ${goal.dailyCalorieTarget}');
      buffer.writeln();
    }

    // Recent meals for variety
    if (recentMeals.isNotEmpty) {
      buffer.writeln('Recent Meals (for variety):');
      for (final meal in recentMeals.take(10)) {
        buffer.writeln('- ${meal.name} (${meal.calories} cal)');
      }
      buffer.writeln();
    }

    // Instructions
    buffer.writeln('Please provide meal recommendations that:');
    buffer.writeln('1. Respect dietary restrictions and preferences');
    buffer.writeln(
      '2. Fit within the calorie target (suggest meals ranging from 300-700 calories)',
    );
    buffer.writeln('3. Are different from recent meals');
    buffer.writeln(
      '4. Include a variety of meal types (breakfast, lunch, dinner, snack)',
    );
    buffer.writeln();

    buffer.writeln('Return ONLY valid JSON in this exact format:');
    buffer.writeln('{');
    buffer.writeln('  "recommendations": [');
    buffer.writeln('    {');
    buffer.writeln('      "name": "Meal name",');
    buffer.writeln('      "description": "Brief description",');
    buffer.writeln('      "estimatedCalories": 500,');
    buffer.writeln('      "mealType": "breakfast|lunch|dinner|snack",');
    buffer.writeln('      "ingredients": ["ingredient1", "ingredient2", ...]');
    buffer.writeln('    }');
    buffer.writeln('  ]');
    buffer.writeln('}');

    return buffer.toString();
  }

  String _buildHabitsAnalysisPrompt(
    List<MealEntry> meals,
    List<WeightEntry> weights,
    List<WorkoutEntry> workouts,
    DateTime startDate,
    DateTime endDate,
  ) {
    final buffer = StringBuffer();
    buffer.writeln('You are a nutrition and fitness analyst.');
    buffer.writeln('Analyze the following eating and exercise data:');
    buffer.writeln();

    // Date range
    buffer.writeln(
      'Analysis Period: ${startDate.toLocal().toString().split(' ')[0]} to ${endDate.toLocal().toString().split(' ')[0]}',
    );
    buffer.writeln();

    // Meal data summary
    buffer.writeln('Meal Data:');
    if (meals.isEmpty) {
      buffer.writeln('- No meals logged in this period');
    } else {
      final totalCalories = meals.fold<int>(
        0,
        (sum, m) => (sum + m.calories).toInt(),
      );
      final avgCalories = totalCalories / meals.length;
      buffer.writeln('- Total Meals Logged: ${meals.length}');
      buffer.writeln('- Total Calories: $totalCalories');
      buffer.writeln(
        '- Average Calories per Meal: ${avgCalories.toStringAsFixed(1)}',
      );

      // Meal types distribution
      final mealTypes = <String, int>{};
      for (final meal in meals) {
        mealTypes[meal.mealType.toString()] =
            (mealTypes[meal.mealType.toString()] ?? 0) + 1;
      }
      buffer.writeln(
        '- Meal Types: ${mealTypes.entries.map((e) => "${e.key}: ${e.value}").join(", ")}',
      );
    }
    buffer.writeln();

    // Weight data
    buffer.writeln('Weight Tracking:');
    if (weights.isEmpty) {
      buffer.writeln('- No weight entries in this period');
    } else {
      weights.sort((a, b) => a.date.compareTo(b.date));
      final firstWeight = weights.first.weight;
      final lastWeight = weights.last.weight;
      final weightChange = lastWeight - firstWeight;
      buffer.writeln('- Starting Weight: ${firstWeight.toStringAsFixed(1)} kg');
      buffer.writeln('- Ending Weight: ${lastWeight.toStringAsFixed(1)} kg');
      buffer.writeln(
        '- Weight Change: ${weightChange >= 0 ? "+" : ""}${weightChange.toStringAsFixed(1)} kg',
      );
    }
    buffer.writeln();

    // Workout data
    buffer.writeln('Workout Activity:');
    if (workouts.isEmpty) {
      buffer.writeln('- No workouts logged in this period');
    } else {
      final totalDuration = workouts.fold<int>(0, (sum, w) => sum + w.duration);
      buffer.writeln('- Total Workouts: ${workouts.length}');
      buffer.writeln('- Total Duration: $totalDuration minutes');
      buffer.writeln(
        '- Average Duration: ${(totalDuration / workouts.length).toStringAsFixed(1)} minutes',
      );
    }
    buffer.writeln();

    // Analysis request
    buffer.writeln('Based on this data, provide:');
    buffer.writeln('1. A summary of the user\'s eating and exercise habits');
    buffer.writeln('2. Key insights about their progress and patterns');
    buffer.writeln('3. Actionable suggestions for improvement');
    buffer.writeln('4. Positive habits to reinforce');
    buffer.writeln('5. Areas that need improvement');
    buffer.writeln();

    buffer.writeln('Return ONLY valid JSON in this exact format:');
    buffer.writeln('{');
    buffer.writeln('  "summary": "Overall summary of the analysis period",');
    buffer.writeln('  "insights": ["insight1", "insight2", ...],');
    buffer.writeln('  "suggestions": ["suggestion1", "suggestion2", ...],');
    buffer.writeln('  "positiveHabits": ["habit1", "habit2", ...],');
    buffer.writeln('  "areasToImprove": ["area1", "area2", ...]');
    buffer.writeln('}');

    return buffer.toString();
  }

  /// Extract JSON from AI response (handles markdown code blocks)
  String _extractJson(String text) {
    // Remove markdown code blocks if present
    final jsonMatch = RegExp(
      r'```(?:json)?\s*([\s\S]*?)\s*```',
    ).firstMatch(text);
    if (jsonMatch != null) {
      return jsonMatch.group(1)!.trim();
    }

    // Look for JSON object boundaries
    final jsonStart = text.indexOf('{');
    final jsonEnd = text.lastIndexOf('}');
    if (jsonStart != -1 && jsonEnd != -1 && jsonEnd > jsonStart) {
      return text.substring(jsonStart, jsonEnd + 1);
    }

    return text.trim();
  }
}
