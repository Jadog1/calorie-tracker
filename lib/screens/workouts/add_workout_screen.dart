import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:uuid/uuid.dart';
import '../../models/workout_entry.dart';
import '../../models/workout_routine.dart';
import '../../services/workout_service.dart';

class AddWorkoutScreen extends StatefulWidget {
  final WorkoutEntry? existingWorkout;
  final WorkoutRoutine? routine;

  const AddWorkoutScreen({super.key, this.existingWorkout, this.routine});

  @override
  State<AddWorkoutScreen> createState() => _AddWorkoutScreenState();
}

class _AddWorkoutScreenState extends State<AddWorkoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();
  final _durationController = TextEditingController();
  final _descriptionController = TextEditingController();
  final WorkoutService _workoutService = WorkoutService();
  final String userId = FirebaseAuth.instance.currentUser!.uid;

  DateTime _selectedDate = DateTime.now();
  bool _saveAsRoutine = false;
  bool _isLoading = false;

  @override
  void initState() {
    super.initState();

    if (widget.existingWorkout != null) {
      // Editing existing workout
      final workout = widget.existingWorkout!;
      _nameController.text = workout.name;
      _durationController.text = workout.duration.toString();
      _descriptionController.text = workout.description ?? '';
      _selectedDate = workout.date;
    } else if (widget.routine != null) {
      // Starting from routine
      final routine = widget.routine!;
      _nameController.text = routine.name;
      _durationController.text = routine.estimatedDuration.toString();
      _descriptionController.text = routine.description ?? '';
    }
  }

  @override
  void dispose() {
    _nameController.dispose();
    _durationController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }

  Future<void> _selectDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2020),
      lastDate: DateTime.now(),
    );

    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  Future<void> _saveWorkout() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _isLoading = true);

    try {
      final workout = WorkoutEntry(
        id: widget.existingWorkout?.id ?? const Uuid().v4(),
        userId: userId,
        name: _nameController.text.trim(),
        duration: int.parse(_durationController.text.trim()),
        description: _descriptionController.text.trim().isEmpty
            ? null
            : _descriptionController.text.trim(),
        date: _selectedDate,
        routineId: widget.routine?.id,
      );

      if (widget.existingWorkout != null) {
        await _workoutService.updateWorkout(workout);
      } else {
        await _workoutService.addWorkout(workout);
      }

      // Save as routine if checkbox is checked
      if (_saveAsRoutine && widget.existingWorkout == null) {
        final routine = WorkoutRoutine(
          id: const Uuid().v4(),
          userId: userId,
          name: workout.name,
          description: workout.description,
          estimatedDuration: workout.duration,
        );
        await _workoutService.createRoutine(routine);
      }

      if (mounted) {
        Navigator.pop(context, true);
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              widget.existingWorkout != null
                  ? 'Workout updated'
                  : 'Workout logged',
            ),
          ),
        );
      }
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error saving workout: $e')));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.existingWorkout != null ? 'Edit Workout' : 'Add Workout',
        ),
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(16),
          children: [
            // Name field
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(
                labelText: 'Workout Name',
                hintText: 'e.g., Morning Run, Chest Day',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.fitness_center),
              ),
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter a workout name';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Duration field
            TextFormField(
              controller: _durationController,
              decoration: const InputDecoration(
                labelText: 'Duration (minutes)',
                hintText: 'e.g., 45',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.timer),
              ),
              keyboardType: TextInputType.number,
              validator: (value) {
                if (value == null || value.trim().isEmpty) {
                  return 'Please enter duration';
                }
                final duration = int.tryParse(value.trim());
                if (duration == null || duration <= 0) {
                  return 'Please enter a valid duration';
                }
                return null;
              },
            ),
            const SizedBox(height: 16),

            // Description field
            TextFormField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                labelText: 'Description (optional)',
                hintText: 'e.g., 3x10 bench press, 3x12 squats',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.description),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 16),

            // Date picker
            Card(
              child: ListTile(
                leading: const Icon(Icons.calendar_today),
                title: const Text('Date'),
                subtitle: Text(
                  '${_selectedDate.month}/${_selectedDate.day}/${_selectedDate.year}',
                ),
                trailing: const Icon(Icons.chevron_right),
                onTap: _selectDate,
              ),
            ),
            const SizedBox(height: 16),

            // Save as routine checkbox (only for new workouts)
            if (widget.existingWorkout == null && widget.routine == null)
              Card(
                child: CheckboxListTile(
                  title: const Text('Save as Routine'),
                  subtitle: const Text(
                    'Save this workout as a reusable template',
                  ),
                  value: _saveAsRoutine,
                  onChanged: (value) {
                    setState(() => _saveAsRoutine = value ?? false);
                  },
                  secondary: const Icon(Icons.playlist_add),
                ),
              ),

            const SizedBox(height: 24),

            // Save button
            FilledButton(
              onPressed: _isLoading ? null : _saveWorkout,
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 16),
                child: _isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(
                        widget.existingWorkout != null
                            ? 'Update Workout'
                            : 'Log Workout',
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
