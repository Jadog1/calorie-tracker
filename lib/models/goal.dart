enum GoalType { weightLoss, weightGain, maintenance }

class Goal {
  final String id;
  final String userId;
  final GoalType goalType;
  final double? targetWeight;
  final int dailyCalorieTarget;
  final DateTime startDate;
  final DateTime? targetDate;
  final bool isActive;

  Goal({
    required this.id,
    required this.userId,
    required this.goalType,
    this.targetWeight,
    required this.dailyCalorieTarget,
    required this.startDate,
    this.targetDate,
    required this.isActive,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'goalType': goalType.name,
      'targetWeight': targetWeight,
      'dailyCalorieTarget': dailyCalorieTarget,
      'startDate': startDate.millisecondsSinceEpoch,
      'targetDate': targetDate?.millisecondsSinceEpoch,
      'isActive': isActive,
    };
  }

  factory Goal.fromMap(Map<String, dynamic> map) {
    return Goal(
      id: map['id'] as String,
      userId: map['userId'] as String,
      goalType: GoalType.values.firstWhere(
        (e) => e.name == map['goalType'],
        orElse: () => GoalType.maintenance,
      ),
      targetWeight: map['targetWeight'] != null
          ? (map['targetWeight'] as num).toDouble()
          : null,
      dailyCalorieTarget: map['dailyCalorieTarget'] as int,
      startDate: DateTime.fromMillisecondsSinceEpoch(map['startDate'] as int),
      targetDate: map['targetDate'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['targetDate'] as int)
          : null,
      isActive: map['isActive'] as bool,
    );
  }

  Goal copyWith({
    String? id,
    String? userId,
    GoalType? goalType,
    double? targetWeight,
    int? dailyCalorieTarget,
    DateTime? startDate,
    DateTime? targetDate,
    bool? isActive,
  }) {
    return Goal(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      goalType: goalType ?? this.goalType,
      targetWeight: targetWeight ?? this.targetWeight,
      dailyCalorieTarget: dailyCalorieTarget ?? this.dailyCalorieTarget,
      startDate: startDate ?? this.startDate,
      targetDate: targetDate ?? this.targetDate,
      isActive: isActive ?? this.isActive,
    );
  }
}
