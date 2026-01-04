import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/goal.dart';

class GoalService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Create a new goal
  /// When creating a new active goal, consider deactivating the old one first
  Future<void> createGoal(Goal goal) async {
    await _firestore
        .collection('users')
        .doc(goal.userId)
        .collection('goals')
        .doc(goal.id)
        .set(goal.toMap());
  }

  /// Update an existing goal
  Future<void> updateGoal(Goal goal) async {
    await _firestore
        .collection('users')
        .doc(goal.userId)
        .collection('goals')
        .doc(goal.id)
        .update(goal.toMap());
  }

  /// Get the currently active goal for a user
  Future<Goal?> getActiveGoal(String userId) async {
    final snapshot = await _firestore
        .collection('users')
        .doc(userId)
        .collection('goals')
        .where('isActive', isEqualTo: true)
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) {
      return null;
    }

    return Goal.fromMap(snapshot.docs.first.data());
  }

  /// Get goal history for a user (including inactive goals)
  Future<List<Goal>> getGoalHistory(String userId) async {
    final snapshot = await _firestore
        .collection('users')
        .doc(userId)
        .collection('goals')
        .orderBy('startDate', descending: true)
        .get();

    return snapshot.docs.map((doc) => Goal.fromMap(doc.data())).toList();
  }

  /// Deactivate the current active goal (useful when creating a new one)
  Future<void> deactivateCurrentGoal(String userId) async {
    final activeGoal = await getActiveGoal(userId);

    if (activeGoal != null) {
      await updateGoal(activeGoal.copyWith(isActive: false));
    }
  }
}
