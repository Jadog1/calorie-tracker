class HabitsAnalysis {
  final String? id;
  final DateTime? createdAt;
  final String summary;
  final List<String> insights;
  final List<String> suggestions;
  final List<String> positiveHabits;
  final List<String> areasToImprove;

  HabitsAnalysis({
    this.id,
    this.createdAt,
    required this.summary,
    required this.insights,
    required this.suggestions,
    required this.positiveHabits,
    required this.areasToImprove,
  });

  factory HabitsAnalysis.fromJson(Map<String, dynamic> json) {
    return HabitsAnalysis(
      id: json['id'] as String?,
      createdAt: json['createdAt'] != null
          ? DateTime.fromMillisecondsSinceEpoch(json['createdAt'] as int)
          : null,
      summary: json['summary'] as String,
      insights: (json['insights'] as List<dynamic>)
          .map((e) => e.toString())
          .toList(),
      suggestions: (json['suggestions'] as List<dynamic>)
          .map((e) => e.toString())
          .toList(),
      positiveHabits: (json['positiveHabits'] as List<dynamic>)
          .map((e) => e.toString())
          .toList(),
      areasToImprove: (json['areasToImprove'] as List<dynamic>)
          .map((e) => e.toString())
          .toList(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'createdAt': createdAt?.millisecondsSinceEpoch,
      'summary': summary,
      'insights': insights,
      'suggestions': suggestions,
      'positiveHabits': positiveHabits,
      'areasToImprove': areasToImprove,
    };
  }

  HabitsAnalysis copyWith({
    String? id,
    DateTime? createdAt,
    String? summary,
    List<String>? insights,
    List<String>? suggestions,
    List<String>? positiveHabits,
    List<String>? areasToImprove,
  }) {
    return HabitsAnalysis(
      id: id ?? this.id,
      createdAt: createdAt ?? this.createdAt,
      summary: summary ?? this.summary,
      insights: insights ?? this.insights,
      suggestions: suggestions ?? this.suggestions,
      positiveHabits: positiveHabits ?? this.positiveHabits,
      areasToImprove: areasToImprove ?? this.areasToImprove,
    );
  }
}
