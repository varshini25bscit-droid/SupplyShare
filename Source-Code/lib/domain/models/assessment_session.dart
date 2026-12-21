import 'enums.dart';
import 'missing_action_gap.dart';
import 'question_response.dart';

class AssessmentSummarySnapshot {
  final int overallPercent;
  final SeverityLevel overallBand;
  final Map<String, int> pillarPercents;
  final List<MissingActionGap> gaps;
  final DateTime generatedAt;

  const AssessmentSummarySnapshot({
    required this.overallPercent,
    required this.overallBand,
    required this.pillarPercents,
    required this.gaps,
    required this.generatedAt,
  });

  AssessmentSummarySnapshot copyWith({
    int? overallPercent,
    SeverityLevel? overallBand,
    Map<String, int>? pillarPercents,
    List<MissingActionGap>? gaps,
    DateTime? generatedAt,
  }) {
    return AssessmentSummarySnapshot(
      overallPercent: overallPercent ?? this.overallPercent,
      overallBand: overallBand ?? this.overallBand,
      pillarPercents: pillarPercents ?? this.pillarPercents,
      gaps: gaps ?? this.gaps,
      generatedAt: generatedAt ?? this.generatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'overallPercent': overallPercent,
        'overallBand': enumName(overallBand),
        'pillarPercents': pillarPercents,
        'gaps': gaps.map((g) => g.toJson()).toList(),
        'generatedAt': generatedAt.toIso8601String(),
      };

  factory AssessmentSummarySnapshot.fromJson(Map<String, dynamic> json) {
    final rawPillars = (json['pillarPercents'] as Map?) ?? const {};
    return AssessmentSummarySnapshot(
      overallPercent: (json['overallPercent'] as num?)?.toInt() ?? 0,
      overallBand: enumFromName(SeverityLevel.values, json['overallBand'] as String?, SeverityLevel.critical),
      pillarPercents: rawPillars.map((k, v) => MapEntry(k.toString(), (v as num).toInt())),
      gaps: ((json['gaps'] as List?) ?? const [])
          .whereType<Map>()
          .map((e) => MissingActionGap.fromJson(e.cast<String, dynamic>()))
          .toList(),
      generatedAt: DateTime.tryParse(json['generatedAt'] as String? ?? '') ?? DateTime.fromMillisecondsSinceEpoch(0),
    );
  }
}

class AssessmentSession {
  final String id;
  final String title;
  final DateTime createdAt;
  final DateTime updatedAt;
  final DateTime? completedAt;
  final AssessmentStatus status;
  final List<QuestionResponse> responses;
  final AssessmentSummarySnapshot? summarySnapshot;

  const AssessmentSession({
    required this.id,
    required this.title,
    required this.createdAt,
    required this.updatedAt,
    required this.completedAt,
    required this.status,
    required this.responses,
    required this.summarySnapshot,
  });

  AssessmentSession copyWith({
    String? id,
    String? title,
    DateTime? createdAt,
    DateTime? updatedAt,
    DateTime? completedAt,
    bool clearCompletedAt = false,
    AssessmentStatus? status,
    List<QuestionResponse>? responses,
    AssessmentSummarySnapshot? summarySnapshot,
    bool clearSummary = false,
  }) {
    return AssessmentSession(
      id: id ?? this.id,
      title: title ?? this.title,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      completedAt: clearCompletedAt ? null : (completedAt ?? this.completedAt),
      status: status ?? this.status,
      responses: responses ?? this.responses,
      summarySnapshot: clearSummary ? null : (summarySnapshot ?? this.summarySnapshot),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
        'completedAt': completedAt?.toIso8601String(),
        'status': enumName(status),
        'responses': responses.map((r) => r.toJson()).toList(),
        'summarySnapshot': summarySnapshot?.toJson(),
      };

  factory AssessmentSession.fromJson(Map<String, dynamic> json) {
    return AssessmentSession(
      id: json['id'] as String? ?? '',
      title: json['title'] as String? ?? 'Assessment',
      createdAt: DateTime.tryParse(json['createdAt'] as String? ?? '') ?? DateTime.fromMillisecondsSinceEpoch(0),
      updatedAt: DateTime.tryParse(json['updatedAt'] as String? ?? '') ?? DateTime.fromMillisecondsSinceEpoch(0),
      completedAt: json['completedAt'] == null ? null : DateTime.tryParse(json['completedAt'] as String),
      status: enumFromName(AssessmentStatus.values, json['status'] as String?, AssessmentStatus.draft),
      responses: ((json['responses'] as List?) ?? const [])
          .whereType<Map>()
          .map((e) => QuestionResponse.fromJson(e.cast<String, dynamic>()))
          .toList(),
      summarySnapshot: json['summarySnapshot'] is Map
          ? AssessmentSummarySnapshot.fromJson((json['summarySnapshot'] as Map).cast<String, dynamic>())
          : null,
    );
  }
}
