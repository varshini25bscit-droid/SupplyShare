import "../models/models.dart";

class GapDetector {
  const GapDetector();

  SeverityLevel _severityFor({
    required AnswerValue answer,
    required double riskWeight,
    required double pillarPriority,
  }) {
    final score = (riskWeight * (answer == AnswerValue.no ? 2.0 : 1.0)) + (pillarPriority * 0.5);
    if (answer == AnswerValue.no && score >= 5.0) return SeverityLevel.critical;
    if (score >= 4.0) return SeverityLevel.high;
    if (score >= 2.5) return SeverityLevel.moderate;
    return SeverityLevel.ready; // low impact / monitor
  }

  /// Converts no/partial answers into MissingActionGap objects ranked by
  /// riskWeight, answer gap severity, and pillar priority.
  List<MissingActionGap> detect({
    required List<AssessmentPillar> pillars,
    required List<AssessmentQuestion> questions,
    required List<QuestionResponse> responses,
  }) {
    final pillarById = {for (final p in pillars) p.id: p};
    final responseByQ = {for (final r in responses) r.questionId: r};
    final gaps = <MissingActionGap>[];

    for (final q in questions) {
      final resp = responseByQ[q.id];
      if (resp == null) continue;
      if (resp.value != AnswerValue.no && resp.value != AnswerValue.partial) continue;
      final pillar = pillarById[q.pillarId];
      final pillarPriority = (pillar?.weight ?? 0.1) * 10; // 1.0-2.0ish scale
      final severity = _severityFor(
        answer: resp.value,
        riskWeight: q.riskWeight,
        pillarPriority: pillarPriority,
      );
      gaps.add(MissingActionGap(
        questionId: q.id,
        pillarId: q.pillarId,
        severity: severity,
        title: q.prompt,
        rationale: q.whyItMatters,
        recommendedAction: q.suggestedAction,
        timeframe: q.suggestedTimeframe,
      ));
    }

    gaps.sort((a, b) {
      final sev = a.severity.index.compareTo(b.severity.index); // critical first (enum order)
      if (sev != 0) return sev;
      final qa = questions.firstWhere((q) => q.id == a.questionId, orElse: () => questions.first);
      final qb = questions.firstWhere((q) => q.id == b.questionId, orElse: () => questions.first);
      final rw = qb.riskWeight.compareTo(qa.riskWeight);
      if (rw != 0) return rw;
      final pa = pillarById[a.pillarId]?.weight ?? 0;
      final pb = pillarById[b.pillarId]?.weight ?? 0;
      return pb.compareTo(pa);
    });
    return gaps;
  }
}
