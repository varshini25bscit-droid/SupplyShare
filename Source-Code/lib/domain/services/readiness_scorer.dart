import "../models/models.dart";

class ReadinessResult {
  final int overallPercent;
  final SeverityLevel overallBand;
  final Map<String, int> pillarPercents;

  const ReadinessResult({
    required this.overallPercent,
    required this.overallBand,
    required this.pillarPercents,
  });
}

class ReadinessScorer {
  const ReadinessScorer();

  /// Maps score to band: Critical 0-39, Developing 40-69, Prepared 70-89, Strong 90-100.
  SeverityLevel bandFor(int percent) {
    if (percent >= 90) return SeverityLevel.ready; // Strong
    if (percent >= 70) return SeverityLevel.moderate; // Prepared
    if (percent >= 40) return SeverityLevel.high; // Developing
    return SeverityLevel.critical; // Critical
  }

  String bandLabel(SeverityLevel band) {
    switch (band) {
      case SeverityLevel.ready:
        return "Strong";
      case SeverityLevel.moderate:
        return "Prepared";
      case SeverityLevel.high:
        return "Developing";
      case SeverityLevel.critical:
        return "Critical";
    }
  }

  double _valueFor(AnswerValue value) {
    switch (value) {
      case AnswerValue.yes:
        return 1.0;
      case AnswerValue.partial:
        return 0.5;
      case AnswerValue.no:
        return 0.0;
      case AnswerValue.notApplicable:
        return 0.0;
    }
  }

  ReadinessResult calculate({
    required List<AssessmentPillar> pillars,
    required List<AssessmentQuestion> questions,
    required List<QuestionResponse> responses,
  }) {
    final responseByQ = <String, QuestionResponse>{
      for (final r in responses) r.questionId: r,
    };

    final pillarPercents = <String, int>{};
    double overallWeighted = 0;
    double overallWeightTotal = 0;

    for (final pillar in pillars) {
      final pillarQuestions = questions.where((q) => q.pillarId == pillar.id);
      double earned = 0;
      double max = 0;
      for (final q in pillarQuestions) {
        final resp = responseByQ[q.id];
        if (resp == null || resp.value == AnswerValue.notApplicable) {
          continue; // N/A excluded safely
        }
        final w = q.riskWeight <= 0 ? 1.0 : q.riskWeight;
        earned += _valueFor(resp.value) * w;
        max += 1.0 * w;
      }
      final pct = max == 0 ? 0 : ((earned / max) * 100).round().clamp(0, 100);
      pillarPercents[pillar.id] = pct;
      final pw = pillar.weight <= 0 ? 1.0 : pillar.weight;
      overallWeighted += pct * pw;
      overallWeightTotal += pw;
    }

    final overall = overallWeightTotal == 0
        ? 0
        : (overallWeighted / overallWeightTotal).round().clamp(0, 100);
    return ReadinessResult(
      overallPercent: overall,
      overallBand: bandFor(overall),
      pillarPercents: pillarPercents,
    );
  }
}
