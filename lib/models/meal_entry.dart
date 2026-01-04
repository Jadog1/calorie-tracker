enum MealType { breakfast, lunch, dinner, snack }

class MealEntry {
  final String id;
  final String userId;
  final String name;
  final double calories;
  final double? protein;
  final double? carbs;
  final double? fat;
  final MealType mealType;
  final DateTime date;
  final String? foodId;
  final String? servingId;
  final double? servingAmount;
  final bool isManualEntry;
  final DateTime createdAt;

  MealEntry({
    required this.id,
    required this.userId,
    required this.name,
    required this.calories,
    this.protein,
    this.carbs,
    this.fat,
    required this.mealType,
    required this.date,
    this.foodId,
    this.servingId,
    this.servingAmount,
    required this.isManualEntry,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'userId': userId,
      'name': name,
      'calories': calories,
      'protein': protein,
      'carbs': carbs,
      'fat': fat,
      'mealType': mealType.name,
      'date': date.millisecondsSinceEpoch,
      'foodId': foodId,
      'servingId': servingId,
      'servingAmount': servingAmount,
      'isManualEntry': isManualEntry,
      'createdAt': createdAt.millisecondsSinceEpoch,
    };
  }

  factory MealEntry.fromMap(Map<String, dynamic> map) {
    return MealEntry(
      id: map['id'] as String,
      userId: map['userId'] as String,
      name: map['name'] as String,
      calories: (map['calories'] as num).toDouble(),
      protein: map['protein'] != null
          ? (map['protein'] as num).toDouble()
          : null,
      carbs: map['carbs'] != null ? (map['carbs'] as num).toDouble() : null,
      fat: map['fat'] != null ? (map['fat'] as num).toDouble() : null,
      mealType: MealType.values.firstWhere(
        (e) => e.name == map['mealType'],
        orElse: () => MealType.snack,
      ),
      date: DateTime.fromMillisecondsSinceEpoch(map['date'] as int),
      foodId: map['foodId'] as String?,
      servingId: map['servingId'] as String?,
      servingAmount: map['servingAmount'] != null
          ? (map['servingAmount'] as num).toDouble()
          : null,
      isManualEntry: map['isManualEntry'] as bool,
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['createdAt'] as int),
    );
  }

  MealEntry copyWith({
    String? id,
    String? userId,
    String? name,
    double? calories,
    double? protein,
    double? carbs,
    double? fat,
    MealType? mealType,
    DateTime? date,
    String? foodId,
    String? servingId,
    double? servingAmount,
    bool? isManualEntry,
    DateTime? createdAt,
  }) {
    return MealEntry(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      calories: calories ?? this.calories,
      protein: protein ?? this.protein,
      carbs: carbs ?? this.carbs,
      fat: fat ?? this.fat,
      mealType: mealType ?? this.mealType,
      date: date ?? this.date,
      foodId: foodId ?? this.foodId,
      servingId: servingId ?? this.servingId,
      servingAmount: servingAmount ?? this.servingAmount,
      isManualEntry: isManualEntry ?? this.isManualEntry,
      createdAt: createdAt ?? this.createdAt,
    );
  }
}
