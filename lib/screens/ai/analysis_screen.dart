import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../models/habits_analysis.dart';
import '../../services/ai_service.dart';
import '../../services/meal_service.dart';
import '../../services/weight_service.dart';
import '../../services/workout_service.dart';
import '../../widgets/analysis_card.dart';

enum TimeRange { week, month }

class AnalysisScreen extends StatefulWidget {
  const AnalysisScreen({super.key});

  @override
  State<AnalysisScreen> createState() => _AnalysisScreenState();
}

class _AnalysisScreenState extends State<AnalysisScreen> {
  final AIService _aiService = AIService();
  final MealService _mealService = MealService();
  final WeightService _weightService = WeightService();
  final WorkoutService _workoutService = WorkoutService();
  final String _userId = FirebaseAuth.instance.currentUser!.uid;

  TimeRange _selectedRange = TimeRange.week;
  HabitsAnalysis? _analysis;
  bool _isLoading = false;
  String? _errorMessage;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('AI Habits Analysis')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  children: [
                    const Icon(Icons.analytics, size: 48, color: Colors.blue),
                    const SizedBox(height: 12),
                    const Text(
                      'Analyze Your Habits',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Get AI-powered insights into your eating and exercise habits.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: Colors.grey),
                    ),
                    const SizedBox(height: 16),
                    SegmentedButton<TimeRange>(
                      segments: const [
                        ButtonSegment(
                          value: TimeRange.week,
                          label: Text('Past Week'),
                          icon: Icon(Icons.calendar_view_week),
                        ),
                        ButtonSegment(
                          value: TimeRange.month,
                          label: Text('Past Month'),
                          icon: Icon(Icons.calendar_month),
                        ),
                      ],
                      selected: {_selectedRange},
                      onSelectionChanged: (Set<TimeRange> newSelection) {
                        setState(() {
                          _selectedRange = newSelection.first;
                        });
                      },
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton.icon(
                      onPressed: _isLoading ? null : _performAnalysis,
                      icon: const Icon(Icons.insights),
                      label: const Text('Analyze'),
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 24,
                          vertical: 12,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (_isLoading)
              const Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      CircularProgressIndicator(),
                      SizedBox(height: 16),
                      Text('Analyzing your data...'),
                    ],
                  ),
                ),
              )
            else if (_errorMessage != null)
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.error_outline,
                        size: 64,
                        color: Colors.red,
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Error',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 32),
                        child: Text(
                          _errorMessage!,
                          textAlign: TextAlign.center,
                          style: const TextStyle(color: Colors.grey),
                        ),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _performAnalysis,
                        child: const Text('Try Again'),
                      ),
                    ],
                  ),
                ),
              )
            else if (_analysis == null)
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.insights_outlined,
                        size: 64,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'No analysis yet',
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Select a time range and click Analyze',
                        style: TextStyle(color: Colors.grey),
                      ),
                    ],
                  ),
                ),
              )
            else
              Expanded(
                child: SingleChildScrollView(
                  child: AnalysisCard(analysis: _analysis!),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Future<void> _performAnalysis() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      // Calculate date range
      final endDate = DateTime.now();
      final startDate = _selectedRange == TimeRange.week
          ? endDate.subtract(const Duration(days: 7))
          : endDate.subtract(const Duration(days: 30));

      // Load data
      final meals = await _mealService.getMealsForDateRange(
        _userId,
        startDate,
        endDate,
      );

      final weights = await _weightService.getWeightHistory(_userId);
      // Filter weights to the date range
      final filteredWeights = weights.where((w) {
        return w.date.isAfter(startDate.subtract(const Duration(days: 1))) &&
            w.date.isBefore(endDate.add(const Duration(days: 1)));
      }).toList();

      final workouts = await _workoutService.getWorkoutsForDateRange(
        _userId,
        startDate,
        endDate,
      );

      // Check if there's enough data
      if (meals.isEmpty && filteredWeights.isEmpty && workouts.isEmpty) {
        throw Exception(
          'Not enough data to analyze. Start logging meals, weight, or workouts!',
        );
      }

      // Perform analysis
      final analysis = await _aiService.analyzeEatingHabits(
        meals,
        filteredWeights,
        workouts,
        startDate,
        endDate,
      );

      setState(() {
        _analysis = analysis;
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _errorMessage = e.toString();
        _isLoading = false;
      });
    }
  }
}
