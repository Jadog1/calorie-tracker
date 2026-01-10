import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:uuid/uuid.dart';
import '../models/habits_analysis.dart';

class HabitService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final Uuid _uuid = const Uuid();

  /// Save a habit analysis
  Future<HabitsAnalysis> saveAnalysis(
    String userId,
    HabitsAnalysis analysis,
  ) async {
    final String id = _uuid.v4();
    final DateTime now = DateTime.now();

    final analysisWithMeta = analysis.copyWith(id: id, createdAt: now);

    await _firestore
        .collection('users')
        .doc(userId)
        .collection('habit_analyses')
        .doc(id)
        .set(analysisWithMeta.toJson());

    return analysisWithMeta;
  }

  /// Get analysis history
  Future<List<HabitsAnalysis>> getAnalysisHistory(String userId) async {
    final snapshot = await _firestore
        .collection('users')
        .doc(userId)
        .collection('habit_analyses')
        .orderBy('createdAt', descending: true)
        .get();

    return snapshot.docs
        .map((doc) => HabitsAnalysis.fromJson(doc.data()))
        .toList();
  }

  /// Delete an analysis
  Future<void> deleteAnalysis(String userId, String analysisId) async {
    await _firestore
        .collection('users')
        .doc(userId)
        .collection('habit_analyses')
        .doc(analysisId)
        .delete();
  }
}
