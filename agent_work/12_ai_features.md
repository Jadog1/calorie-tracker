# Agent Plan: AI Features

## Objective
Implement AI meal recommendations and eating habit analysis using Firebase AI (Vertex AI).

## Service Implementation

### AI Service (`lib/services/ai_service.dart`)
Use gemini developer package.

#### Meal Recommendations
Method: `getMealRecommendations(UserProfile, Goal?, recentMeals)` → List<MealRecommendation>

Prompt construction:
- Include user dietary restrictions
- Include ingredient preferences
- Include calorie target from goal
- Include recent meals for variety
- Request specific format (JSON-parseable)

Response model `MealRecommendation`:
- name (String)
- description (String)
- estimatedCalories (int)
- mealType (String)
- ingredients (List<String>)

#### Eating Habits Analysis
Method: `analyzeEatingHabits(meals, weights, workouts, timeRange)` → HabitsAnalysis

Prompt construction:
- Summarize meal data (totals, averages, patterns)
- Include weight changes
- Include workout frequency
- Request insights and suggestions

Response model `HabitsAnalysis`:
- summary (String)
- insights (List<String>)
- suggestions (List<String>)
- positiveHabits (List<String>)
- areasToImprove (List<String>)

## Screens

### AI Recommendations Screen (`lib/screens/ai/recommendations_screen.dart`)
- "Get Recommendations" button
- Display recommendation cards
- Regenerate button
- Loading state during generation

### AI Analysis Screen (`lib/screens/ai/analysis_screen.dart`)
- Time range selector (week, month)
- "Analyze" button
- Display analysis results
- Sections for insights, suggestions
- Loading state

## Widgets

### Recommendation Card (`lib/widgets/recommendation_card.dart`)
- Meal name and description
- Estimated calories
- Ingredients list
- "Add to Log" action (manual entry)

### Analysis Summary Card (`lib/widgets/analysis_card.dart`)
- Summary text
- Expandable sections for details

## Prompt Engineering Notes
- Be specific about output format
- Include system context about app purpose
- Request concise, actionable advice
- Handle edge cases (no data, insufficient data)

## Error Handling
- API failures
- Parsing errors (fallback display)
- Rate limiting awareness

## Dependencies
Requires: 02_data_models, 04_firestore_service, 09_user_profile_ui (for profile data)
