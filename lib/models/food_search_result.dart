import 'serving.dart';

class FoodSearchResult {
  final String foodId;
  final String foodName;
  final String? brandName;
  final String foodType;
  final List<Serving> servings;

  FoodSearchResult({
    required this.foodId,
    required this.foodName,
    this.brandName,
    required this.foodType,
    required this.servings,
  });

  Map<String, dynamic> toMap() {
    return {
      'foodId': foodId,
      'foodName': foodName,
      'brandName': brandName,
      'foodType': foodType,
      'servings': servings.map((s) => s.toMap()).toList(),
    };
  }

  factory FoodSearchResult.fromMap(Map<String, dynamic> map) {
    return FoodSearchResult(
      foodId: map['foodId'] as String,
      foodName: map['foodName'] as String,
      brandName: map['brandName'] as String?,
      foodType: map['foodType'] as String,
      servings: (map['servings'] as List<dynamic>)
          .map((s) => Serving.fromMap(s as Map<String, dynamic>))
          .toList(),
    );
  }

  FoodSearchResult copyWith({
    String? foodId,
    String? foodName,
    String? brandName,
    String? foodType,
    List<Serving>? servings,
  }) {
    return FoodSearchResult(
      foodId: foodId ?? this.foodId,
      foodName: foodName ?? this.foodName,
      brandName: brandName ?? this.brandName,
      foodType: foodType ?? this.foodType,
      servings: servings ?? this.servings,
    );
  }
}
