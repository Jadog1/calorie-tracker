import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/weight_entry.dart';

class WeightService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Add a new weight entry
  Future<void> addWeight(WeightEntry weight) async {
    await _firestore
        .collection('users')
        .doc(weight.userId)
        .collection('weights')
        .doc(weight.id)
        .set(weight.toMap());
  }

  /// Update an existing weight entry
  Future<void> updateWeight(WeightEntry weight) async {
    await _firestore
        .collection('users')
        .doc(weight.userId)
        .collection('weights')
        .doc(weight.id)
        .update(weight.toMap());
  }

  /// Delete a weight entry
  Future<void> deleteWeight(String userId, String weightId) async {
    await _firestore
        .collection('users')
        .doc(userId)
        .collection('weights')
        .doc(weightId)
        .delete();
  }

  /// Get weight history for a user
  /// If limit is provided, returns that many entries, otherwise returns all
  Future<List<WeightEntry>> getWeightHistory(
    String userId, {
    int? limit,
  }) async {
    var query = _firestore
        .collection('users')
        .doc(userId)
        .collection('weights')
        .orderBy('date', descending: true);

    if (limit != null) {
      query = query.limit(limit);
    }

    final snapshot = await query.get();

    return snapshot.docs.map((doc) => WeightEntry.fromMap(doc.data())).toList();
  }

  /// Get the latest weight entry for a user
  Future<WeightEntry?> getLatestWeight(String userId) async {
    final snapshot = await _firestore
        .collection('users')
        .doc(userId)
        .collection('weights')
        .orderBy('date', descending: true)
        .limit(1)
        .get();

    if (snapshot.docs.isEmpty) {
      return null;
    }

    return WeightEntry.fromMap(snapshot.docs.first.data());
  }
}
