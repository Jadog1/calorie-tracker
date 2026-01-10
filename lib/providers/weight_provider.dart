import 'package:flutter/foundation.dart';
import '../models/weight_entry.dart';
import '../services/weight_service.dart';

enum WeightUnit { kg, lbs }

class WeightProvider with ChangeNotifier {
  final WeightService _weightService;
  final String userId;

  List<WeightEntry> _weightHistory = [];
  WeightEntry? _latestWeight;
  bool _isLoading = false;
  String? _error;
  WeightUnit _unit = WeightUnit.lbs;

  WeightProvider({required WeightService weightService, required this.userId})
    : _weightService = weightService {
    loadWeightHistory();
  }

  List<WeightEntry> get weightHistory => _weightHistory;
  WeightEntry? get latestWeight => _latestWeight;
  bool get isLoading => _isLoading;
  String? get error => _error;
  WeightUnit get unit => _unit;

  void setUnit(WeightUnit newUnit) {
    if (_unit != newUnit) {
      _unit = newUnit;
      notifyListeners();
    }
  }

  double kgToLbs(double kg) => kg * 2.20462;
  double lbsToKg(double lbs) => lbs / 2.20462;

  String formatWeight(double weightInKg) {
    final weight = _unit == WeightUnit.kg ? weightInKg : kgToLbs(weightInKg);
    return '${weight.toStringAsFixed(1)} ${_unit.name}';
  }

  double displayToBase(double displayWeight) {
    return _unit == WeightUnit.kg ? displayWeight : lbsToKg(displayWeight);
  }

  double baseToDisplay(double baseWeight) {
    return _unit == WeightUnit.kg ? baseWeight : kgToLbs(baseWeight);
  }

  /// Load all weight history for the user
  Future<void> loadWeightHistory({int? limit}) async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      _weightHistory = await _weightService.getWeightHistory(
        userId,
        limit: limit,
      );
      if (_weightHistory.isNotEmpty) {
        _latestWeight = _weightHistory.first;
      }
      _error = null;
    } catch (e) {
      _error = e.toString();
      debugPrint('Error loading weight history: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  /// Add a new weight entry
  Future<void> addWeight({
    required double weight,
    required DateTime date,
    String? notes,
  }) async {
    try {
      final entry = WeightEntry(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        userId: userId,
        weight: weight,
        date: date,
        notes: notes,
      );

      await _weightService.addWeight(entry);
      await loadWeightHistory();
    } catch (e) {
      _error = e.toString();
      debugPrint('Error adding weight: $e');
      notifyListeners();
      rethrow;
    }
  }

  /// Update an existing weight entry
  Future<void> updateWeight(WeightEntry entry) async {
    try {
      await _weightService.updateWeight(entry);
      await loadWeightHistory();
    } catch (e) {
      _error = e.toString();
      debugPrint('Error updating weight: $e');
      notifyListeners();
      rethrow;
    }
  }

  /// Delete a weight entry
  Future<void> deleteWeight(String weightId) async {
    try {
      await _weightService.deleteWeight(userId, weightId);
      await loadWeightHistory();
    } catch (e) {
      _error = e.toString();
      debugPrint('Error deleting weight: $e');
      notifyListeners();
      rethrow;
    }
  }

  /// Get weight change from a specific period ago
  double? getWeightChange({int daysAgo = 7}) {
    if (_weightHistory.length < 2) return null;

    final cutoffDate = DateTime.now().subtract(Duration(days: daysAgo));
    final oldWeight = _weightHistory
        .where((entry) => entry.date.isBefore(cutoffDate))
        .firstOrNull;

    if (oldWeight == null || _latestWeight == null) return null;

    return _latestWeight!.weight - oldWeight.weight;
  }

  /// Clear any error messages
  void clearError() {
    _error = null;
    notifyListeners();
  }
}
