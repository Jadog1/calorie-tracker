enum ActivityLevel { sedentary, light, moderate, active, veryActive }

class UserProfile {
  final String uid;
  final String email;
  final String? displayName;
  final int? age;
  final double? weight;
  final double? height;
  final ActivityLevel activityLevel;
  final List<String> dietaryRestrictions;
  final List<String> ingredientPreferences;
  final String? customDescription;
  final DateTime createdAt;
  final DateTime updatedAt;

  UserProfile({
    required this.uid,
    required this.email,
    this.displayName,
    this.age,
    this.weight,
    this.height,
    required this.activityLevel,
    required this.dietaryRestrictions,
    required this.ingredientPreferences,
    this.customDescription,
    required this.createdAt,
    required this.updatedAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'email': email,
      'displayName': displayName,
      'age': age,
      'weight': weight,
      'height': height,
      'activityLevel': activityLevel.name,
      'dietaryRestrictions': dietaryRestrictions,
      'ingredientPreferences': ingredientPreferences,
      'customDescription': customDescription,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'updatedAt': updatedAt.millisecondsSinceEpoch,
    };
  }

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      uid: map['uid'] as String,
      email: map['email'] as String,
      displayName: map['displayName'] as String?,
      age: map['age'] as int?,
      weight: map['weight'] as double?,
      height: map['height'] as double?,
      activityLevel: ActivityLevel.values.firstWhere(
        (e) => e.name == map['activityLevel'],
        orElse: () => ActivityLevel.sedentary,
      ),
      dietaryRestrictions: List<String>.from(map['dietaryRestrictions'] ?? []),
      ingredientPreferences: List<String>.from(
        map['ingredientPreferences'] ?? [],
      ),
      customDescription: map['customDescription'] as String?,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] as int),
      updatedAt: DateTime.fromMillisecondsSinceEpoch(map['updatedAt'] as int),
    );
  }

  UserProfile copyWith({
    String? uid,
    String? email,
    String? displayName,
    int? age,
    double? weight,
    double? height,
    ActivityLevel? activityLevel,
    List<String>? dietaryRestrictions,
    List<String>? ingredientPreferences,
    String? customDescription,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserProfile(
      uid: uid ?? this.uid,
      email: email ?? this.email,
      displayName: displayName ?? this.displayName,
      age: age ?? this.age,
      weight: weight ?? this.weight,
      height: height ?? this.height,
      activityLevel: activityLevel ?? this.activityLevel,
      dietaryRestrictions: dietaryRestrictions ?? this.dietaryRestrictions,
      ingredientPreferences:
          ingredientPreferences ?? this.ingredientPreferences,
      customDescription: customDescription ?? this.customDescription,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
