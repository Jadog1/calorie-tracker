import 'package:flutter/material.dart';
import '../screens/main_shell.dart';
import '../screens/auth/login_screen.dart';
import '../screens/auth/signup_screen.dart';
import '../screens/meals/add_meal_screen.dart';
import '../screens/meals/all_meals_screen.dart';
import '../screens/weight/weight_screen.dart';
import '../screens/weight/all_weight_entries_screen.dart';
import '../screens/workouts/add_workout_screen.dart';
import '../screens/workouts/all_workouts_screen.dart';
import '../screens/workouts/routines_screen.dart';
import '../screens/workouts/edit_routine_screen.dart';
import '../screens/goals/edit_goal_screen.dart';
import '../screens/goals/goals_screen.dart';
import '../screens/profile/edit_profile_screen.dart';
import '../screens/ai/recommendations_screen.dart';
import '../screens/ai/analysis_screen.dart';
import '../widgets/auth_gate.dart';

/// App-wide router configuration
class AppRouter {
  static const String home = '/';
  static const String login = '/login';
  static const String signup = '/signup';
  static const String addMeal = '/meal/add';
  static const String editMeal = '/meal/edit';
  static const String allMeals = '/meals/all';
  static const String addWeight = '/weight/add';
  static const String allWeightEntries = '/weight/all';
  static const String addWorkout = '/workout/add';
  static const String allWorkouts = '/workouts/all';
  static const String routines = '/workout/routines';
  static const String editRoutine = '/workout/routines/edit';
  static const String goals = '/goals';
  static const String editGoal = '/goals/edit';
  static const String editProfile = '/profile/edit';
  static const String aiRecommendations = '/ai/recommendations';
  static const String aiAnalysis = '/ai/analysis';

  /// Generate routes for MaterialApp
  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case home:
        return MaterialPageRoute(
          builder: (_) => const AuthGate(child: MainShell()),
        );

      case login:
        return MaterialPageRoute(builder: (_) => const LoginScreen());

      case signup:
        return MaterialPageRoute(builder: (_) => const SignUpScreen());

      case addMeal:
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => AddMealScreen(mealToEdit: args?['meal']),
        );

      case editMeal:
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => AddMealScreen(mealToEdit: args?['meal']),
        );

      case allMeals:
        return MaterialPageRoute(builder: (_) => const AllMealsScreen());

      case addWeight:
        return MaterialPageRoute(builder: (_) => const WeightScreen());

      case allWeightEntries:
        return MaterialPageRoute(
          builder: (_) => const AllWeightEntriesScreen(),
        );

      case addWorkout:
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => AddWorkoutScreen(
            existingWorkout: args?['workout'],
            routine: args?['routine'],
          ),
        );

      case allWorkouts:
        return MaterialPageRoute(builder: (_) => const AllWorkoutsScreen());

      case routines:
        return MaterialPageRoute(builder: (_) => const RoutinesScreen());

      case editRoutine:
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => EditRoutineScreen(routine: args?['routine']),
        );

      case goals:
        return MaterialPageRoute(builder: (_) => const GoalsScreen());

      case editGoal:
        final args = settings.arguments as Map<String, dynamic>?;
        return MaterialPageRoute(
          builder: (_) => EditGoalScreen(goal: args?['goal']),
        );

      case editProfile:
        return MaterialPageRoute(builder: (_) => const EditProfileScreen());

      case aiRecommendations:
        return MaterialPageRoute(builder: (_) => const RecommendationsScreen());

      case aiAnalysis:
        return MaterialPageRoute(builder: (_) => const AnalysisScreen());

      default:
        return _errorRoute('Route not found: ${settings.name}');
    }
  }

  /// Error route for undefined routes
  static Route<dynamic> _errorRoute(String message) {
    return MaterialPageRoute(
      builder: (_) => Scaffold(
        appBar: AppBar(title: const Text('Error')),
        body: Center(child: Text(message)),
      ),
    );
  }
}

/// Navigation helper methods
class NavigationHelper {
  /// Navigate to a route
  static Future<T?> navigateTo<T>(
    BuildContext context,
    String routeName, {
    Map<String, dynamic>? arguments,
  }) {
    return Navigator.of(context).pushNamed<T>(routeName, arguments: arguments);
  }

  /// Navigate to a route and replace the current route
  static Future<T?> navigateAndReplace<T>(
    BuildContext context,
    String routeName, {
    Map<String, dynamic>? arguments,
  }) {
    return Navigator.of(
      context,
    ).pushReplacementNamed<T, void>(routeName, arguments: arguments);
  }

  /// Navigate to a route and clear the navigation stack
  static Future<T?> navigateAndRemoveUntil<T>(
    BuildContext context,
    String routeName, {
    Map<String, dynamic>? arguments,
  }) {
    return Navigator.of(context).pushNamedAndRemoveUntil<T>(
      routeName,
      (route) => false,
      arguments: arguments,
    );
  }

  /// Go back to the previous screen
  static void goBack(BuildContext context, [dynamic result]) {
    Navigator.of(context).pop(result);
  }
}
