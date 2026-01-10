import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/workout_entry.dart';
import '../models/workout_routine.dart';

class WorkoutService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  // ============ Workout Entry Methods ============

  /// Add a new workout entry
  Future<void> addWorkout(WorkoutEntry workout) async {
    await _firestore
        .collection('users')
        .doc(workout.userId)
        .collection('workouts')
        .doc(workout.id)
        .set(workout.toMap());
  }

  /// Update an existing workout entry
  Future<void> updateWorkout(WorkoutEntry workout) async {
    await _firestore
        .collection('users')
        .doc(workout.userId)
        .collection('workouts')
        .doc(workout.id)
        .update(workout.toMap());
  }

  /// Delete a workout entry
  Future<void> deleteWorkout(String userId, String workoutId) async {
    await _firestore
        .collection('users')
        .doc(userId)
        .collection('workouts')
        .doc(workoutId)
        .delete();
  }

  /// Get workouts for a date range
  Future<List<WorkoutEntry>> getWorkoutsForDateRange(
    String userId,
    DateTime start,
    DateTime end,
  ) async {
    final snapshot = await _firestore
        .collection('users')
        .doc(userId)
        .collection('workouts')
        .where('date', isGreaterThanOrEqualTo: start.millisecondsSinceEpoch)
        .where('date', isLessThanOrEqualTo: end.millisecondsSinceEpoch)
        .orderBy('date', descending: true)
        .get();

    return snapshot.docs
        .map((doc) => WorkoutEntry.fromMap(doc.data()))
        .toList();
  }

  // ============ Workout Routine Methods ============

  /// Create a new workout routine
  Future<void> createRoutine(WorkoutRoutine routine) async {
    await _firestore
        .collection('users')
        .doc(routine.userId)
        .collection('routines')
        .doc(routine.id)
        .set(routine.toMap());
  }

  /// Update an existing workout routine
  Future<void> updateRoutine(WorkoutRoutine routine) async {
    await _firestore
        .collection('users')
        .doc(routine.userId)
        .collection('routines')
        .doc(routine.id)
        .update(routine.toMap());
  }

  /// Delete a workout routine
  Future<void> deleteRoutine(String userId, String routineId) async {
    await _firestore
        .collection('users')
        .doc(userId)
        .collection('routines')
        .doc(routineId)
        .delete();
  }

  /// Get all routines for a user
  Future<List<WorkoutRoutine>> getRoutines(String userId) async {
    final snapshot = await _firestore
        .collection('users')
        .doc(userId)
        .collection('routines')
        .orderBy('name')
        .get();

    return snapshot.docs
        .map((doc) => WorkoutRoutine.fromMap(doc.data()))
        .toList();
  }

  /// Get a specific routine by ID
  Future<WorkoutRoutine?> getRoutine(String userId, String routineId) async {
    final doc = await _firestore
        .collection('users')
        .doc(userId)
        .collection('routines')
        .doc(routineId)
        .get();

    if (!doc.exists) {
      return null;
    }

    return WorkoutRoutine.fromMap(doc.data()!);
  }
}
