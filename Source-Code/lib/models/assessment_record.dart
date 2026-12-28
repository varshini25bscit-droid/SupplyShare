/// Immutable record of a completed preparedness assessment.
class AssessmentRecord {
  const AssessmentRecord({
    required this.id,
    required this.timestamp,
    required this.scorePercent,
    required this.answers,
    this.categoryScores = const <String, int>{},
  });

  final String id;
  final DateTime timestamp;
  final int scorePercent;
  final List<bool> answers;
  final Map<String, int> categoryScores;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'id': id,
        'timestamp': timestamp.toIso8601String(),
        'scorePercent': scorePercent,
        'answers': answers,
        'categoryScores': categoryScores,
      };

  factory AssessmentRecord.fromJson(Map<String, dynamic> json) {
    final rawAnswers = json['answers'];
    final answers = rawAnswers is List
        ? rawAnswers.map((e) => e == true).toList(growable: false)
        : const <bool>[];

    final rawCategories = json['categoryScores'];
    final categoryScores = <String, int>{};
    if (rawCategories is Map) {
      for (final entry in rawCategories.entries) {
        final value = entry.value;
        if (value is num) {
          categoryScores[entry.key.toString()] = value.toInt();
        }
      }
    }

    return AssessmentRecord(
      id: (json['id'] ?? '').toString(),
      timestamp: DateTime.tryParse((json['timestamp'] ?? '').toString()) ??
          DateTime.fromMillisecondsSinceEpoch(0),
      scorePercent: (json['scorePercent'] as num?)?.toInt() ?? 0,
      answers: answers,
      categoryScores: categoryScores,
    );
  }
}
