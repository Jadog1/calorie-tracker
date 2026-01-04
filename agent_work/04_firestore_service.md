# Agent Plan: Firestore Database Service

## Objective
Create Firestore service layer for all CRUD operations.

## Firestore Collections Structure
```
users/{userId}                    - UserProfile document
users/{userId}/meals/{mealId}     - MealEntry documents
users/{userId}/weights/{weightId} - WeightEntry documents
users/{userId}/workouts/{workoutId} - WorkoutEntry documents
users/{userId}/routines/{routineId} - WorkoutRoutine documents
users/{userId}/goals/{goalId}     - Goal documents
```

## Service Methods

### UserService (`lib/services/user_service.dart`)
- `createUserProfile(UserProfile)`
- `getUserProfile(userId)` → UserProfile?
- `updateUserProfile(UserProfile)`
- `userProfileStream(userId)` → Stream<UserProfile?>

### MealService (`lib/services/meal_service.dart`)
- `addMeal(MealEntry)`
- `updateMeal(MealEntry)`
- `deleteMeal(userId, mealId)`
- `getMealsForDate(userId, date)` → List<MealEntry>
- `getMealsForDateRange(userId, start, end)` → List<MealEntry>
- `getRecentMeals(userId, limit)` → List<MealEntry> (for suggestions)
- `getFrequentMeals(userId, limit)` → List<MealEntry> (for auto-suggest)

### WeightService (`lib/services/weight_service.dart`)
- `addWeight(WeightEntry)`
- `updateWeight(WeightEntry)`
- `deleteWeight(userId, weightId)`
- `getWeightHistory(userId, limit?)` → List<WeightEntry>
- `getLatestWeight(userId)` → WeightEntry?

### WorkoutService (`lib/services/workout_service.dart`)
- `addWorkout(WorkoutEntry)`
- `updateWorkout(WorkoutEntry)`
- `deleteWorkout(userId, workoutId)`
- `getWorkoutsForDateRange(userId, start, end)`
- Routine CRUD methods

### GoalService (`lib/services/goal_service.dart`)
- `createGoal(Goal)`
- `updateGoal(Goal)`
- `getActiveGoal(userId)` → Goal?
- `getGoalHistory(userId)` → List<Goal>

## Implementation Notes
- All queries scoped to userId for security
- Use batch writes where appropriate
- Return Streams for real-time updates on dashboard

## Dependencies
Requires: 01_project_setup, 02_data_models
