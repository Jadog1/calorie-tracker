# Agent Plan: Data Models

## Objective
Create all Dart data models for the application with Firestore serialization.

## Models to Create

### 1. UserProfile (`lib/models/user_profile.dart`)
Fields:
- `uid` (String) - Firebase Auth UID
- `email` (String)
- `displayName` (String?)
- `age` (int?)
- `weight` (double?) - current weight in kg
- `height` (double?) - height in cm
- `activityLevel` (enum: sedentary, light, moderate, active, veryActive)
- `dietaryRestrictions` (List<String>) - e.g., vegetarian, gluten-free
- `ingredientPreferences` (List<String>) - ingredients to include/avoid
- `customDescription` (String?) - user-defined persona
- `createdAt`, `updatedAt` (DateTime)

### 2. MealEntry (`lib/models/meal_entry.dart`)
Fields:
- `id` (String)
- `userId` (String)
- `name` (String)
- `calories` (double)
- `protein` (double?)
- `carbs` (double?)
- `fat` (double?)
- `mealType` (enum: breakfast, lunch, dinner, snack)
- `date` (DateTime) - supports historical entries
- `foodId` (String?) - FatSecret food_id if from search
- `servingId` (String?) - FatSecret serving_id
- `servingAmount` (double?)
- `isManualEntry` (bool)
- `createdAt` (DateTime)

### 3. WeightEntry (`lib/models/weight_entry.dart`)
Fields:
- `id` (String)
- `userId` (String)
- `weight` (double) - in kg
- `date` (DateTime)
- `notes` (String?)

### 4. WorkoutEntry (`lib/models/workout_entry.dart`)
Fields:
- `id` (String)
- `userId` (String)
- `name` (String)
- `duration` (int) - minutes
- `description` (String?)
- `date` (DateTime)
- `routineId` (String?) - if saved from routine

### 5. WorkoutRoutine (`lib/models/workout_routine.dart`)
Fields:
- `id` (String)
- `userId` (String)
- `name` (String)
- `description` (String?)
- `estimatedDuration` (int)

### 6. Goal (`lib/models/goal.dart`)
Fields:
- `id` (String)
- `userId` (String)
- `goalType` (enum: weightLoss, weightGain, maintenance)
- `targetWeight` (double?)
- `dailyCalorieTarget` (int)
- `startDate` (DateTime)
- `targetDate` (DateTime?)
- `isActive` (bool)

### 7. FoodSearchResult (`lib/models/food_search_result.dart`)
Fields matching FatSecret API response:
- `foodId` (String)
- `foodName` (String)
- `brandName` (String?)
- `foodType` (String) - "Brand" or "Generic"
- `servings` (List<Serving>)

### 8. Serving (`lib/models/serving.dart`)
- `servingId` (String)
- `description` (String)
- `calories` (double)
- `protein` (double)
- `carbs` (double)
- `fat` (double)
- `metricAmount` (double?)
- `metricUnit` (String?)

## Implementation Notes
- Each model needs `toMap()` and `fromMap()` for Firestore
- Use factory constructors for fromMap
- Include `copyWith` methods for immutability

## Dependencies
Requires: 01_project_setup (folder structure)
