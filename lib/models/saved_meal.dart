class SavedMeal {
  final String id;
  final String userId;
  final String name;
  final String description;
  final int estimatedCalories;
  final String mealType;
  final List<String> ingredients;
  final DateTime savedAt;

  final bool isAiGenerated;
  final Map<String, dynamic>? originalAiResponse;
  final DateTime? lastUsed;

  SavedMeal({
    required this.id,
    required this.userId,
    required this.name,
    required this.description,
    required this.estimatedCalories,
    required this.mealType,
    required this.ingredients,
    required this.savedAt,
    this.isAiGenerated = false,
    this.originalAiResponse,
    this.lastUsed,
  });

  factory SavedMeal.fromMap(Map<String, dynamic> map) {
    return SavedMeal(
      id: map['id'] as String,
      userId: map['userId'] as String,
      name: map['name'] as String,
      description: map['description'] as String,
      estimatedCalories: map['estimatedCalories'] as int,
      mealType: map['mealType'] as String,
      ingredients: List<String>.from(map['ingredients'] as List<dynamic>),
      savedAt: DateTime.fromMillisecondsSinceEpoch(map['savedAt'] as int),
      isAiGenerated: map['isAiGenerated'] as bool? ?? false,
      originalAiResponse: map['originalAiResponse'] as Map<String, dynamic>?,
      lastUsed: map['lastUsed'] != null
          ? DateTime.fromMillisecondsSinceEpoch(map['lastUsed'] as int)
          : null,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'name': name,
      'description': description,
      'estimatedCalories': estimatedCalories,
      'mealType': mealType,
      'ingredients': ingredients,
      'savedAt': savedAt.millisecondsSinceEpoch,
      'isAiGenerated': isAiGenerated,
      if (originalAiResponse != null) 'originalAiResponse': originalAiResponse,
      if (lastUsed != null) 'lastUsed': lastUsed!.millisecondsSinceEpoch,
    };
  }
}
