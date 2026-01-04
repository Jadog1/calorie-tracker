class WorkoutEntry {
  final String id;
  final String userId;
  final String name;
  final int duration;
  final String? description;
  final DateTime date;
  final String? routineId;

  WorkoutEntry({
    required this.id,
    required this.userId,
    required this.name,
    required this.duration,
    this.description,
    required this.date,
    this.routineId,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'name': name,
      'duration': duration,
      'description': description,
      'date': date.millisecondsSinceEpoch,
      'routineId': routineId,
    };
  }

  factory WorkoutEntry.fromMap(Map<String, dynamic> map) {
    return WorkoutEntry(
      id: map['id'] as String,
      userId: map['userId'] as String,
      name: map['name'] as String,
      duration: map['duration'] as int,
      description: map['description'] as String?,
      date: DateTime.fromMillisecondsSinceEpoch(map['date'] as int),
      routineId: map['routineId'] as String?,
    );
  }

  WorkoutEntry copyWith({
    String? id,
    String? userId,
    String? name,
    int? duration,
    String? description,
    DateTime? date,
    String? routineId,
  }) {
    return WorkoutEntry(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      duration: duration ?? this.duration,
      description: description ?? this.description,
      date: date ?? this.date,
      routineId: routineId ?? this.routineId,
    );
  }
}
