class HabitsAnalysis {
  final String summary;
  final List<String> insights;
  final List<String> suggestions;
  final List<String> positiveHabits;
  final List<String> areasToImprove;

  HabitsAnalysis({
    required this.summary,
    required this.insights,
    required this.suggestions,
    required this.positiveHabits,
    required this.areasToImprove,
  });

  factory HabitsAnalysis.fromJson(Map<String, dynamic> json) {
    return HabitsAnalysis(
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
      'summary': summary,
      'insights': insights,
      'suggestions': suggestions,
      'positiveHabits': positiveHabits,
      'areasToImprove': areasToImprove,
    };
  }
}
