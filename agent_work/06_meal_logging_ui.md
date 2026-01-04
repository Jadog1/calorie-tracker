# Agent Plan: Meal Logging UI

## Objective
Build the meal logging interface with search and manual entry.

## Screens

### 1. Daily Log Screen (`lib/screens/meals/daily_log_screen.dart`)
- Date picker to select day (supports historical)
- List of meals for selected date grouped by meal type
- Total calories/macros summary for day
- FAB to add new meal
- Swipe to delete meals
- Tap to edit meal

### 2. Add/Edit Meal Screen (`lib/screens/meals/add_meal_screen.dart`)
- Toggle between "Search" and "Manual Entry" modes
- Date picker (defaults to today, allows historical)
- Meal type selector (breakfast, lunch, dinner, snack)

**Search Mode:**
- Search text field
- Search results list from FatSecret
- Tap result to select
- Serving size selector (from available servings)
- Serving quantity input

**Manual Mode:**
- Name text field
- Calories input (required)
- Optional: protein, carbs, fat inputs

- Save button

### 3. Food Search Widget (`lib/widgets/food_search.dart`)
- Debounced search input
- Loading state
- Results list with calories preview
- "No results" state

### 4. Meal Suggestions Widget (`lib/widgets/meal_suggestions.dart`)
- Show frequently eaten meals
- Show recent meals
- Tap to quick-add (pre-fill add meal form)

## State Management
- MealProvider for current day's meals
- Handle date changes
- Optimistic updates on add/delete

## Implementation Notes
- Use FatSecretService for search
- Use MealService for CRUD
- Calculate totals client-side from meal list

## Dependencies
Requires: 02_data_models, 04_firestore_service, 05_fatsecret_service
