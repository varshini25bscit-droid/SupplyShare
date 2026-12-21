import 'enums.dart';

class MissingActionGap {
  final String questionId;
  final String pillarId;
  final SeverityLevel severity;
  final String title;
  final String rationale;
  final String recommendedAction;
  final String timeframe;

  const MissingActionGap({
    required this.questionId,
    required this.pillarId,
    required this.severity,
    required this.title,
    required this.rationale,
    required this.recommendedAction,
    required this.timeframe,
  });

  MissingActionGap copyWith({
    String? questionId,
    String? pillarId,
    SeverityLevel? severity,
    String? title,
    String? rationale,
    String? recommendedAction,
    String? timeframe,
  }) {
    return MissingActionGap(
      questionId: questionId ?? this.questionId,
      pillarId: pillarId ?? this.pillarId,
      severity: severity ?? this.severity,
      title: title ?? this.title,
      rationale: rationale ?? this.rationale,
      recommendedAction: recommendedAction ?? this.recommendedAction,
      timeframe: timeframe ?? this.timeframe,
    );
  }

  Map<String, dynamic> toJson() => {
        'questionId': questionId,
        'pillarId': pillarId,
        'severity': enumName(severity),
        'title': title,
        'rationale': rationale,
        'recommendedAction': recommendedAction,
        'timeframe': timeframe,
      };

  factory MissingActionGap.fromJson(Map<String, dynamic> json) {
    return MissingActionGap(
      questionId: json['questionId'] as String? ?? '',
      pillarId: json['pillarId'] as String? ?? '',
      severity: enumFromName(SeverityLevel.values, json['severity'] as String?, SeverityLevel.moderate),
      title: json['title'] as String? ?? '',
      rationale: json['rationale'] as String? ?? '',
      recommendedAction: json['recommendedAction'] as String? ?? '',
      timeframe: json['timeframe'] as String? ?? '',
    );
  }
}
