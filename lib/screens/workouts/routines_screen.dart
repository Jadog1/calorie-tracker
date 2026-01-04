import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import '../../models/workout_routine.dart';
import '../../services/workout_service.dart';
import '../../widgets/routine_card.dart';
import 'edit_routine_screen.dart';
import 'add_workout_screen.dart';

class RoutinesScreen extends StatefulWidget {
  final VoidCallback? onRoutineUsed;

  const RoutinesScreen({super.key, this.onRoutineUsed});

  @override
  State<RoutinesScreen> createState() => _RoutinesScreenState();
}

class _RoutinesScreenState extends State<RoutinesScreen> {
  final WorkoutService _workoutService = WorkoutService();
  final String userId = FirebaseAuth.instance.currentUser!.uid;
  List<WorkoutRoutine> _routines = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadRoutines();
  }

  Future<void> _loadRoutines() async {
    setState(() => _isLoading = true);
    try {
      final routines = await _workoutService.getRoutines(userId);
      setState(() {
        _routines = routines;
        _isLoading = false;
      });
    } catch (e) {
      setState(() => _isLoading = false);
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Error loading routines: $e')));
      }
    }
  }

  Future<void> _startWorkoutFromRoutine(WorkoutRoutine routine) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => AddWorkoutScreen(routine: routine),
      ),
    );

    if (result == true && widget.onRoutineUsed != null) {
      widget.onRoutineUsed!();
    }
  }

  Future<void> _editRoutine(WorkoutRoutine routine) async {
    final result = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => EditRoutineScreen(routine: routine),
      ),
    );

    if (result == true) {
      _loadRoutines();
    }
  }

  Future<void> _deleteRoutine(WorkoutRoutine routine) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Routine'),
        content: const Text('Are you sure you want to delete this routine?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed == true) {
      try {
        await _workoutService.deleteRoutine(userId, routine.id);
        _loadRoutines();
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(const SnackBar(content: Text('Routine deleted')));
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Error deleting routine: $e')));
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_routines.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.playlist_play,
              size: 64,
              color: Theme.of(
                context,
              ).colorScheme.primary.withValues(alpha: 0.5),
            ),
            const SizedBox(height: 16),
            Text(
              'No routines saved yet',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 8),
            Text(
              'Create a routine from the workout log',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: Theme.of(context).colorScheme.onSurfaceVariant,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 24),
            FilledButton.icon(
              onPressed: () async {
                final result = await Navigator.push<bool>(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const EditRoutineScreen(),
                  ),
                );
                if (result == true) {
                  _loadRoutines();
                }
              },
              icon: const Icon(Icons.add),
              label: const Text('Create Routine'),
            ),
          ],
        ),
      );
    }

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(16),
          child: SizedBox(
            width: double.infinity,
            child: FilledButton.icon(
              onPressed: () async {
                final result = await Navigator.push<bool>(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const EditRoutineScreen(),
                  ),
                );
                if (result == true) {
                  _loadRoutines();
                }
              },
              icon: const Icon(Icons.add),
              label: const Text('Create New Routine'),
            ),
          ),
        ),
        Expanded(
          child: RefreshIndicator(
            onRefresh: _loadRoutines,
            child: ListView.builder(
              itemCount: _routines.length,
              itemBuilder: (context, index) {
                final routine = _routines[index];
                return RoutineCard(
                  routine: routine,
                  onStartWorkout: () => _startWorkoutFromRoutine(routine),
                  onEdit: () => _editRoutine(routine),
                  onDelete: () => _deleteRoutine(routine),
                );
              },
            ),
          ),
        ),
      ],
    );
  }
}
