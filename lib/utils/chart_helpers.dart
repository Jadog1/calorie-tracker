import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import '../models/meal_entry.dart';
import '../models/weight_entry.dart';

/// Helper class for processing and aggregating chart data
class ChartHelpers {
  /// Aggregates meals by date and calculates daily totals
  static Map<DateTime, DailyNutrition> aggregateMealsByDate(
    List<MealEntry> meals,
  ) {
    final Map<DateTime, DailyNutrition> dailyData = {};

    for (final meal in meals) {
      final dateKey = DateTime(meal.date.year, meal.date.month, meal.date.day);

      if (dailyData.containsKey(dateKey)) {
        dailyData[dateKey] = dailyData[dateKey]!.add(meal);
      } else {
        dailyData[dateKey] = DailyNutrition.fromMeal(meal);
      }
    }

    return dailyData;
  }

  /// Prepares calorie data points for line chart
  static List<FlSpot> prepareCalorieDataPoints(
    Map<DateTime, DailyNutrition> dailyData,
    DateTime startDate,
    DateTime endDate,
  ) {
    final List<FlSpot> spots = [];
    final sortedDates = dailyData.keys.toList()..sort();

    for (var i = 0; i < sortedDates.length; i++) {
      final date = sortedDates[i];
      if (date.isAfter(startDate.subtract(const Duration(days: 1))) &&
          date.isBefore(endDate.add(const Duration(days: 1)))) {
        final dayIndex = date.difference(startDate).inDays.toDouble();
        spots.add(FlSpot(dayIndex, dailyData[date]!.calories));
      }
    }

    return spots;
  }

  /// Prepares weight data points for line chart
  static List<FlSpot> prepareWeightDataPoints(
    List<WeightEntry> weights,
    DateTime startDate,
    DateTime endDate,
  ) {
    final List<FlSpot> spots = [];
    final sortedWeights = weights.toList()
      ..sort((a, b) => a.date.compareTo(b.date));

    for (final weight in sortedWeights) {
      if (weight.date.isAfter(startDate.subtract(const Duration(days: 1))) &&
          weight.date.isBefore(endDate.add(const Duration(days: 1)))) {
        final dayIndex = weight.date.difference(startDate).inDays.toDouble();
        spots.add(FlSpot(dayIndex, weight.weight));
      }
    }

    return spots;
  }

  /// Calculates a simple linear trend line for weight data
  static List<FlSpot> calculateWeightTrendLine(List<FlSpot> dataPoints) {
    if (dataPoints.length < 2) return [];

    // Calculate linear regression
    double sumX = 0, sumY = 0, sumXY = 0, sumXX = 0;
    final n = dataPoints.length;

    for (final point in dataPoints) {
      sumX += point.x;
      sumY += point.y;
      sumXY += point.x * point.y;
      sumXX += point.x * point.x;
    }

    final slope = (n * sumXY - sumX * sumY) / (n * sumXX - sumX * sumX);
    final intercept = (sumY - slope * sumX) / n;

    // Create trend line from first to last x value
    final firstX = dataPoints.first.x;
    final lastX = dataPoints.last.x;

    return [
      FlSpot(firstX, slope * firstX + intercept),
      FlSpot(lastX, slope * lastX + intercept),
    ];
  }

  /// Prepares weekly summary data for bar chart
  static List<BarChartGroupData> prepareWeeklySummaryData(
    Map<DateTime, DailyNutrition> dailyData,
    DateTime weekStart,
    int? calorieTarget,
  ) {
    final List<BarChartGroupData> barGroups = [];

    for (var i = 0; i < 7; i++) {
      final date = weekStart.add(Duration(days: i));
      final dateKey = DateTime(date.year, date.month, date.day);
      final calories = dailyData[dateKey]?.calories ?? 0;

      // Determine color based on target
      var barColor = const Color(0xFF4CAF50); // Green - at target
      if (calorieTarget != null) {
        if (calories < calorieTarget * 0.9) {
          barColor = const Color(0xFF2196F3); // Blue - under target
        } else if (calories > calorieTarget * 1.1) {
          barColor = const Color(0xFFF44336); // Red - over target
        }
      }

      barGroups.add(
        BarChartGroupData(
          x: i,
          barRods: [
            BarChartRodData(
              toY: calories,
              color: barColor,
              width: 20,
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(4),
                topRight: Radius.circular(4),
              ),
            ),
          ],
        ),
      );
    }

    return barGroups;
  }

  /// Calculates average calories over a date range
  static double calculateAverageCalories(
    Map<DateTime, DailyNutrition> dailyData,
    DateTime startDate,
    DateTime endDate,
  ) {
    final filteredData = dailyData.entries.where((entry) {
      return entry.key.isAfter(startDate.subtract(const Duration(days: 1))) &&
          entry.key.isBefore(endDate.add(const Duration(days: 1)));
    });

    if (filteredData.isEmpty) return 0;

    final totalCalories = filteredData.fold<double>(
      0,
      (sum, entry) => sum + entry.value.calories,
    );
    return totalCalories / filteredData.length;
  }

  /// Gets the start of the week (Monday) for a given date
  static DateTime getWeekStart(DateTime date) {
    final weekday = date.weekday;
    return DateTime(
      date.year,
      date.month,
      date.day,
    ).subtract(Duration(days: weekday - 1));
  }

  /// Formats date for chart labels
  static String formatChartDate(DateTime date, {bool shortFormat = false}) {
    if (shortFormat) {
      return '${date.month}/${date.day}';
    }
    final months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return '${months[date.month - 1]} ${date.day}';
  }

  /// Gets weekday abbreviation
  static String getWeekdayAbbr(int weekday) {
    const days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
    return days[weekday - 1];
  }
}

/// Helper class to store daily nutrition totals
class DailyNutrition {
  final double calories;
  final double protein;
  final double carbs;
  final double fat;

  DailyNutrition({
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
  });

  factory DailyNutrition.fromMeal(MealEntry meal) {
    return DailyNutrition(
      calories: meal.calories,
      protein: meal.protein ?? 0,
      carbs: meal.carbs ?? 0,
      fat: meal.fat ?? 0,
    );
  }

  DailyNutrition add(MealEntry meal) {
    return DailyNutrition(
      calories: calories + meal.calories,
      protein: protein + (meal.protein ?? 0),
      carbs: carbs + (meal.carbs ?? 0),
      fat: fat + (meal.fat ?? 0),
    );
  }

  /// Calculates total macros in grams
  double get totalMacros => protein + carbs + fat;

  /// Gets protein percentage of total macros
  double get proteinPercentage =>
      totalMacros > 0 ? (protein / totalMacros) * 100 : 0;

  /// Gets carbs percentage of total macros
  double get carbsPercentage =>
      totalMacros > 0 ? (carbs / totalMacros) * 100 : 0;

  /// Gets fat percentage of total macros
  double get fatPercentage => totalMacros > 0 ? (fat / totalMacros) * 100 : 0;
}
