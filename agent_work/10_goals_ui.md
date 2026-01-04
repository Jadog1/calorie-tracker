# Agent Plan: Goals UI

## Objective
Build goal setting and tracking interface.

## Screens

### 1. Goals Screen (`lib/screens/goals/goals_screen.dart`)
- Display active goal (if exists)
- Progress toward goal
- Daily calorie target display
- Button to create/edit goal
- Goal history section

### 2. Create/Edit Goal Screen (`lib/screens/goals/edit_goal_screen.dart`)
Form fields:
- Goal type selector (Weight Loss, Weight Gain, Maintenance)
- Target weight (optional, for weight goals)
- Daily calorie target (required)
- Start date (defaults to today)
- Target date (optional)

Validation:
- Calorie target reasonable range (1000-5000)
- Target date after start date
- Target weight reasonable

### 3. Goal Progress Widget (`lib/widgets/goal_progress.dart`)
- Visual progress indicator
- Days remaining (if target date set)
- Current vs target weight
- Average daily calories vs target

## Logic

### Calorie Target Calculator (Optional Helper)
Based on user profile (if available):
- Calculate BMR using Mifflin-St Jeor equation
- Adjust for activity level
- Suggest deficit/surplus for goal type
- User can override suggestion

## Implementation Notes
- Only one active goal at a time
- Deactivate old goal when creating new
- Use GoalService for CRUD

## Dependencies
Requires: 02_data_models, 04_firestore_service
