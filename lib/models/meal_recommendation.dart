class MealRecommendation {
  final String name;
  final String description;
  final int estimatedCalories;
  final String mealType;
  final List<String> ingredients;

  MealRecommendation({
    required this.name,
    required this.description,
    required this.estimatedCalories,
    required this.mealType,
    required this.ingredients,
  });

  factory MealRecommendation.fromJson(Map<String, dynamic> json) {
    return MealRecommendation(
      name: json['name'] as String,
      description: json['description'] as String,
      estimatedCalories: json['estimatedCalories'] as int,
      mealType: json['mealType'] as String,
      ingredients: (json['ingredients'] as List<dynamic>)
          .map((e) => e.toString())
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'description': description,
      'estimatedCalories': estimatedCalories,
      'mealType': mealType,
      'ingredients': ingredients,
    };
  }
}
