import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:uuid/uuid.dart';
import '../../models/goal.dart';
import '../../models/user_profile.dart';
import '../../services/goal_service.dart';
import '../../services/user_service.dart';
import '../../providers/weight_provider.dart';
import 'package:provider/provider.dart';

class EditGoalScreen extends StatefulWidget {
  final Goal? goal;

  const EditGoalScreen({super.key, this.goal});

  @override
  State<EditGoalScreen> createState() => _EditGoalScreenState();
}

class _EditGoalScreenState extends State<EditGoalScreen> {
  final _formKey = GlobalKey<FormState>();
  final GoalService _goalService = GoalService();
  final UserService _userService = UserService();
  final String _userId = FirebaseAuth.instance.currentUser!.uid;

  // Form fields
  GoalType _selectedGoalType = GoalType.maintenance;
  final TextEditingController _targetWeightController = TextEditingController();
  final TextEditingController _dailyCalorieController = TextEditingController();
  DateTime _startDate = DateTime.now();
  DateTime? _targetDate;

  UserProfile? _userProfile;
  bool _isLoading = false;
  bool _showCalorieCalculator = false;

  @override
  void initState() {
    super.initState();
    _loadUserProfile();

    if (widget.goal != null) {
      // Editing existing goal
      _selectedGoalType = widget.goal!.goalType;
      _dailyCalorieController.text = widget.goal!.dailyCalorieTarget.toString();
      _startDate = widget.goal!.startDate;
      _targetDate = widget.goal!.targetDate;

      // Convert to display unit if needed
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final weightProvider = context.read<WeightProvider>();
        if (widget.goal!.targetWeight != null) {
          final displayWeight = weightProvider.baseToDisplay(
            widget.goal!.targetWeight!,
          );
          _targetWeightController.text = displayWeight.toStringAsFixed(1);
        }
      });
    }
  }

  Future<void> _loadUserProfile() async {
    try {
      final profile = await _userService.getUserProfile(_userId);
      setState(() {
        _userProfile = profile;
      });
    } catch (e) {
      // Profile not found or error - continue without it
    }
  }

  @override
  void dispose() {
    _targetWeightController.dispose();
    _dailyCalorieController.dispose();
    super.dispose();
  }

  Future<void> _saveGoal() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
    });

    try {
      final goal = Goal(
        id: widget.goal?.id ?? const Uuid().v4(),
        userId: _userId,
        goalType: _selectedGoalType,
        targetWeight: _targetWeightController.text.isEmpty
            ? null
            : context.read<WeightProvider>().displayToBase(
                double.parse(_targetWeightController.text),
              ),
        dailyCalorieTarget: int.parse(_dailyCalorieController.text),
        startDate: _startDate,
        targetDate: _targetDate,
        isActive: true,
      );

      // Deactivate old active goal before creating new one
      if (widget.goal == null) {
        await _goalService.deactivateCurrentGoal(_userId);
      }

      if (widget.goal == null) {
        await _goalService.createGoal(goal);
      } else {
        await _goalService.updateGoal(goal);
      }

      if (mounted) {
        Navigator.pop(context, true);
      }
    } catch (e) {
      setState(() {
        _isLoading = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error saving goal: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.goal == null ? 'Create Goal' : 'Edit Goal'),
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16.0),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildGoalTypeSelector(),
                    const SizedBox(height: 24),
                    _buildTargetWeightField(),
                    const SizedBox(height: 24),
                    _buildDailyCalorieField(),
                    if (_userProfile != null &&
                        _userProfile!.age != null &&
                        _userProfile!.weight != null &&
                        _userProfile!.height != null) ...[
                      const SizedBox(height: 8),
                      TextButton.icon(
                        onPressed: () {
                          setState(() {
                            _showCalorieCalculator = !_showCalorieCalculator;
                          });
                        },
                        icon: Icon(
                          _showCalorieCalculator
                              ? Icons.expand_less
                              : Icons.expand_more,
                        ),
                        label: Text(
                          _showCalorieCalculator
                              ? 'Hide Calculator'
                              : 'Show Calorie Calculator',
                        ),
                      ),
                    ],
                    if (_showCalorieCalculator) _buildCalorieCalculator(),
                    const SizedBox(height: 24),
                    _buildStartDateField(),
                    const SizedBox(height: 24),
                    _buildTargetDateField(),
                    const SizedBox(height: 32),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _saveGoal,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                        ),
                        child: Text(
                          widget.goal == null ? 'Create Goal' : 'Save Changes',
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildGoalTypeSelector() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Goal Type',
          style: Theme.of(
            context,
          ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        SegmentedButton<GoalType>(
          segments: const [
            ButtonSegment(
              value: GoalType.weightLoss,
              label: Text('Weight Loss'),
              icon: Icon(Icons.trending_down),
            ),
            ButtonSegment(
              value: GoalType.maintenance,
              label: Text('Maintenance'),
              icon: Icon(Icons.trending_flat),
            ),
            ButtonSegment(
              value: GoalType.weightGain,
              label: Text('Weight Gain'),
              icon: Icon(Icons.trending_up),
            ),
          ],
          selected: {_selectedGoalType},
          onSelectionChanged: (Set<GoalType> newSelection) {
            setState(() {
              _selectedGoalType = newSelection.first;
            });
          },
        ),
      ],
    );
  }

  Widget _buildTargetWeightField() {
    return Consumer<WeightProvider>(
      builder: (context, weightProvider, child) {
        final unitLabel = weightProvider.unit.name;
        final isLbs = weightProvider.unit == WeightUnit.lbs;
        final minWeight = isLbs ? 50.0 : 20.0;
        final maxWeight = isLbs ? 660.0 : 300.0;

        return TextFormField(
          controller: _targetWeightController,
          decoration: InputDecoration(
            labelText: 'Target Weight (optional)',
            hintText: 'Enter target weight in $unitLabel',
            suffixText: unitLabel,
            border: const OutlineInputBorder(),
            helperText: 'Leave empty if no specific weight target',
          ),
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return null; // Optional field
            }

            final weight = double.tryParse(value);
            if (weight == null) {
              return 'Please enter a valid number';
            }

            if (weight < minWeight || weight > maxWeight) {
              return 'Weight must be between $minWeight and $maxWeight $unitLabel';
            }

            return null;
          },
        );
      },
    );
  }

  Widget _buildDailyCalorieField() {
    return TextFormField(
      controller: _dailyCalorieController,
      decoration: const InputDecoration(
        labelText: 'Daily Calorie Target',
        hintText: 'Enter daily calorie target',
        suffixText: 'cal',
        border: OutlineInputBorder(),
      ),
      keyboardType: TextInputType.number,
      validator: (value) {
        if (value == null || value.isEmpty) {
          return 'Please enter a daily calorie target';
        }

        final calories = int.tryParse(value);
        if (calories == null) {
          return 'Please enter a valid number';
        }

        if (calories < 1000 || calories > 5000) {
          return 'Calories must be between 1000 and 5000';
        }

        return null;
      },
    );
  }

  Widget _buildCalorieCalculator() {
    if (_userProfile == null) {
      return const SizedBox.shrink();
    }

    final weightKg = _userProfile!.weight!; // Already in kg internally
    final bmr = _calculateBMR(
      _userProfile!.age!,
      weightKg,
      _userProfile!.height!,
      _userProfile!.email.contains('male'), // Simplified gender detection
    );

    final tdee = _calculateTDEE(bmr, _userProfile!.activityLevel);
    final suggested = _getSuggestedCalories(tdee, _selectedGoalType);

    return Card(
      color: Colors.blue.shade50,
      child: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Calorie Calculator',
              style: Theme.of(
                context,
              ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 12),
            _buildCalculatorRow(
              'BMR (Basal Metabolic Rate)',
              '${bmr.toStringAsFixed(0)} cal',
            ),
            _buildCalculatorRow(
              'TDEE (Total Daily Energy)',
              '${tdee.toStringAsFixed(0)} cal',
            ),
            const Divider(),
            _buildCalculatorRow(
              'Suggested for ${_getGoalTypeName(_selectedGoalType)}',
              '${suggested.toStringAsFixed(0)} cal',
              isBold: true,
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () {
                  _dailyCalorieController.text = suggested.toStringAsFixed(0);
                },
                child: const Text('Use Suggested Value'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCalculatorRow(
    String label,
    String value, {
    bool isBold = false,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: isBold ? FontWeight.bold : null,
            ),
          ),
          Text(
            value,
            style: Theme.of(context).textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: isBold ? Colors.blue.shade700 : null,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStartDateField() {
    return InkWell(
      onTap: () async {
        final date = await showDatePicker(
          context: context,
          initialDate: _startDate,
          firstDate: DateTime(2020),
          lastDate: DateTime.now().add(const Duration(days: 365)),
        );

        if (date != null) {
          setState(() {
            _startDate = date;
          });
        }
      },
      child: InputDecorator(
        decoration: const InputDecoration(
          labelText: 'Start Date',
          border: OutlineInputBorder(),
          suffixIcon: Icon(Icons.calendar_today),
        ),
        child: Text('${_startDate.month}/${_startDate.day}/${_startDate.year}'),
      ),
    );
  }

  Widget _buildTargetDateField() {
    return InkWell(
      onTap: () async {
        final date = await showDatePicker(
          context: context,
          initialDate: _targetDate ?? _startDate.add(const Duration(days: 90)),
          firstDate: _startDate.add(const Duration(days: 1)),
          lastDate: DateTime.now().add(const Duration(days: 730)),
        );

        setState(() {
          _targetDate = date;
        });
      },
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: 'Target Date (optional)',
          border: const OutlineInputBorder(),
          suffixIcon: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (_targetDate != null)
                IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    setState(() {
                      _targetDate = null;
                    });
                  },
                ),
              const Icon(Icons.calendar_today),
            ],
          ),
          helperText: 'Leave empty for open-ended goal',
        ),
        child: Text(
          _targetDate != null
              ? '${_targetDate!.month}/${_targetDate!.day}/${_targetDate!.year}'
              : 'No target date',
          style: TextStyle(color: _targetDate != null ? null : Colors.grey),
        ),
      ),
    );
  }

  // BMR Calculation using Mifflin-St Jeor Equation
  double _calculateBMR(
    int age,
    double weightKg,
    double heightInches,
    bool isMale,
  ) {
    // Current height seems to be in inches, let's keep it for now
    final heightCm = heightInches * 2.54;

    // Mifflin-St Jeor Equation
    if (isMale) {
      return (10 * weightKg) + (6.25 * heightCm) - (5 * age) + 5;
    } else {
      return (10 * weightKg) + (6.25 * heightCm) - (5 * age) - 161;
    }
  }

  // Calculate Total Daily Energy Expenditure based on activity level
  double _calculateTDEE(double bmr, ActivityLevel activityLevel) {
    switch (activityLevel) {
      case ActivityLevel.sedentary:
        return bmr * 1.2; // Little to no exercise
      case ActivityLevel.light:
        return bmr * 1.375; // Light exercise 1-3 days/week
      case ActivityLevel.moderate:
        return bmr * 1.55; // Moderate exercise 3-5 days/week
      case ActivityLevel.active:
        return bmr * 1.725; // Heavy exercise 6-7 days/week
      case ActivityLevel.veryActive:
        return bmr * 1.9; // Very heavy exercise, physical job
    }
  }

  // Get suggested calories based on goal type
  double _getSuggestedCalories(double tdee, GoalType goalType) {
    switch (goalType) {
      case GoalType.weightLoss:
        return tdee - 500; // 500 calorie deficit for ~1 lb/week loss
      case GoalType.weightGain:
        return tdee + 500; // 500 calorie surplus for ~1 lb/week gain
      case GoalType.maintenance:
        return tdee; // Maintain current weight
    }
  }

  String _getGoalTypeName(GoalType type) {
    switch (type) {
      case GoalType.weightLoss:
        return 'Weight Loss';
      case GoalType.weightGain:
        return 'Weight Gain';
      case GoalType.maintenance:
        return 'Maintenance';
    }
  }
}
