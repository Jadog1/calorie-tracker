class Serving {
  final String servingId;
  final String description;
  final double calories;
  final double protein;
  final double carbs;
  final double fat;
  final double? metricAmount;
  final String? metricUnit;

  Serving({
    required this.servingId,
    required this.description,
    required this.calories,
    required this.protein,
    required this.carbs,
    required this.fat,
    this.metricAmount,
    this.metricUnit,
  });

  Map<String, dynamic> toMap() {
    return {
      'servingId': servingId,
      'description': description,
      'calories': calories,
      'protein': protein,
      'carbs': carbs,
      'fat': fat,
      'metricAmount': metricAmount,
      'metricUnit': metricUnit,
    };
  }

  factory Serving.fromMap(Map<String, dynamic> map) {
    return Serving(
      servingId: map['servingId'] as String,
      description: map['description'] as String,
      calories: (map['calories'] as num).toDouble(),
      protein: (map['protein'] as num).toDouble(),
      carbs: (map['carbs'] as num).toDouble(),
      fat: (map['fat'] as num).toDouble(),
      metricAmount: map['metricAmount'] != null
          ? (map['metricAmount'] as num).toDouble()
          : null,
      metricUnit: map['metricUnit'] as String?,
    );
  }

  Serving copyWith({
    String? servingId,
    String? description,
    double? calories,
    double? protein,
    double? carbs,
    double? fat,
    double? metricAmount,
    String? metricUnit,
  }) {
    return Serving(
      servingId: servingId ?? this.servingId,
      description: description ?? this.description,
      calories: calories ?? this.calories,
      protein: protein ?? this.protein,
      carbs: carbs ?? this.carbs,
      fat: fat ?? this.fat,
      metricAmount: metricAmount ?? this.metricAmount,
      metricUnit: metricUnit ?? this.metricUnit,
    );
  }
}
