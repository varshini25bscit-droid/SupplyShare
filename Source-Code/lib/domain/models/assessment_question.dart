class AssessmentQuestion {
  final String id;
  final String pillarId;
  final String prompt;
  final String whyItMatters;
  final String actionTip;
  final double riskWeight;
  final String suggestedAction;
  final String suggestedTimeframe;

  const AssessmentQuestion({
    required this.id,
    required this.pillarId,
    required this.prompt,
    required this.whyItMatters,
    required this.actionTip,
    required this.riskWeight,
    required this.suggestedAction,
    required this.suggestedTimeframe,
  });

  AssessmentQuestion copyWith({
    String? id,
    String? pillarId,
    String? prompt,
    String? whyItMatters,
    String? actionTip,
    double? riskWeight,
    String? suggestedAction,
    String? suggestedTimeframe,
  }) {
    return AssessmentQuestion(
      id: id ?? this.id,
      pillarId: pillarId ?? this.pillarId,
      prompt: prompt ?? this.prompt,
      whyItMatters: whyItMatters ?? this.whyItMatters,
      actionTip: actionTip ?? this.actionTip,
      riskWeight: riskWeight ?? this.riskWeight,
      suggestedAction: suggestedAction ?? this.suggestedAction,
      suggestedTimeframe: suggestedTimeframe ?? this.suggestedTimeframe,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'pillarId': pillarId,
        'prompt': prompt,
        'whyItMatters': whyItMatters,
        'actionTip': actionTip,
        'riskWeight': riskWeight,
        'suggestedAction': suggestedAction,
        'suggestedTimeframe': suggestedTimeframe,
      };

  factory AssessmentQuestion.fromJson(Map<String, dynamic> json) {
    return AssessmentQuestion(
      id: json['id'] as String? ?? '',
      pillarId: json['pillarId'] as String? ?? '',
      prompt: json['prompt'] as String? ?? '',
      whyItMatters: json['whyItMatters'] as String? ?? '',
      actionTip: json['actionTip'] as String? ?? '',
      riskWeight: (json['riskWeight'] as num?)?.toDouble() ?? 1.0,
      suggestedAction: json['suggestedAction'] as String? ?? '',
      suggestedTimeframe: json['suggestedTimeframe'] as String? ?? 'This week',
    );
  }
}
