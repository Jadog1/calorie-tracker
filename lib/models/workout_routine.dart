class WorkoutRoutine {
  final String id;
  final String userId;
  final String name;
  final String? description;
  final int estimatedDuration;

  WorkoutRoutine({
    required this.id,
    required this.userId,
    required this.name,
    this.description,
    required this.estimatedDuration,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'name': name,
      'description': description,
      'estimatedDuration': estimatedDuration,
    };
  }

  factory WorkoutRoutine.fromMap(Map<String, dynamic> map) {
    return WorkoutRoutine(
      id: map['id'] as String,
      userId: map['userId'] as String,
      name: map['name'] as String,
      description: map['description'] as String?,
      estimatedDuration: map['estimatedDuration'] as int,
    );
  }

  WorkoutRoutine copyWith({
    String? id,
    String? userId,
    String? name,
    String? description,
    int? estimatedDuration,
  }) {
    return WorkoutRoutine(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      description: description ?? this.description,
      estimatedDuration: estimatedDuration ?? this.estimatedDuration,
    );
  }
}
