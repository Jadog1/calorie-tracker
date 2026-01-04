/// Application-wide constants
class AppConstants {
  // Private constructor to prevent instantiation
  AppConstants._();

  // ===== FatSecret API =====
  /// Base URL for FatSecret REST API
  static const String fatSecretBaseUrl = 'https://platform.fatsecret.com/rest/';

  /// API endpoints
  static const String fatSecretSearchEndpoint = 'foods/search/v1';
  static const String fatSecretFoodDetailsEndpoint = 'food/v4';

  // ===== Firestore Collections =====
  /// Collection name for user profiles
  static const String usersCollection = 'users';

  /// Collection name for meals/food logs
  static const String mealsCollection = 'meals';

  /// Collection name for weight entries
  static const String weightEntriesCollection = 'weight_entries';

  /// Collection name for workout logs
  static const String workoutsCollection = 'workouts';

  /// Collection name for saved workout routines
  static const String workoutRoutinesCollection = 'workout_routines';

  /// Collection name for user goals
  static const String goalsCollection = 'goals';

  /// Collection name for frequently eaten meals
  static const String frequentMealsCollection = 'frequent_meals';

  /// Collection name for AI meal recommendations
  static const String mealRecommendationsCollection = 'meal_recommendations';

  /// Collection name for AI analysis reports
  static const String aiAnalysisCollection = 'ai_analysis';

  // ===== Default Values =====
  /// Default page size for paginated API calls
  static const int defaultPageSize = 20;

  /// Maximum results to fetch from FatSecret API
  static const int maxSearchResults = 50;

  /// Number of days to show in charts by default
  static const int defaultChartDays = 7;

  /// Minimum password length for user registration
  static const int minPasswordLength = 8;

  /// Default calorie target (can be overridden by user)
  static const int defaultCalorieTarget = 2000;

  /// Activity level multipliers for calorie calculation
  static const Map<String, double> activityMultipliers = {
    'sedentary': 1.2,
    'lightly_active': 1.375,
    'moderately_active': 1.55,
    'very_active': 1.725,
    'extremely_active': 1.9,
  };

  // ===== Date/Time Formats =====
  /// Standard date format for display (e.g., "Jan 3, 2026")
  static const String displayDateFormat = 'MMM d, y';

  /// Full date format for storage (e.g., "2026-01-03")
  static const String storageDateFormat = 'yyyy-MM-dd';

  /// Time format for display (e.g., "2:30 PM")
  static const String displayTimeFormat = 'h:mm a';

  /// DateTime format for timestamps
  static const String timestampFormat = 'yyyy-MM-dd HH:mm:ss';

  // ===== UI Constants =====
  /// Default padding for screens
  static const double defaultPadding = 16.0;

  /// Border radius for cards and containers
  static const double defaultBorderRadius = 12.0;

  /// Chart height
  static const double chartHeight = 300.0;

  // ===== Cache Keys =====
  /// SharedPreferences key for storing user preferences
  static const String userPrefsKey = 'user_preferences';

  /// SharedPreferences key for theme mode
  static const String themeModeKey = 'theme_mode';

  /// SharedPreferences key for last sync timestamp
  static const String lastSyncKey = 'last_sync_timestamp';
}
