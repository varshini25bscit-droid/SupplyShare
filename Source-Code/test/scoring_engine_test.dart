import "package:flutter_test/flutter_test.dart";
import "package:supply_share/domain/models/models.dart";
import "package:supply_share/domain/services/services.dart";

void main() {
  const scorer = ReadinessScorer();
  const detector = GapDetector();
  const generator = ChecklistGenerator();

  const pillars = [
    AssessmentPillar(id: "p1", title: "A", description: "d", focusTag: FocusTag.readiness, weight: 0.6, iconKey: "a"),
    AssessmentPillar(id: "p2", title: "B", description: "d", focusTag: FocusTag.prevention, weight: 0.4, iconKey: "b"),
  ];
  const questions = [
    AssessmentQuestion(id: "q1", pillarId: "p1", prompt: "Q1", whyItMatters: "w1", actionTip: "t1", riskWeight: 3, suggestedAction: "a1", suggestedTimeframe: "Today"),
    AssessmentQuestion(id: "q2", pillarId: "p1", prompt: "Q2", whyItMatters: "w2", actionTip: "t2", riskWeight: 1, suggestedAction: "a2", suggestedTimeframe: "This week"),
    AssessmentQuestion(id: "q3", pillarId: "p2", prompt: "Q3", whyItMatters: "w3", actionTip: "t3", riskWeight: 2, suggestedAction: "a3", suggestedTimeframe: "This month"),
  ];

  test("scorer calculates per-pillar and overall with N/A excluded", () {
    final result = scorer.calculate(pillars: pillars, questions: questions, responses: [
      QuestionResponse(questionId: "q1", value: AnswerValue.yes, note: "", updatedAt: DateTime.utc(2026)),
      QuestionResponse(questionId: "q2", value: AnswerValue.notApplicable, note: "", updatedAt: DateTime.utc(2026)),
      QuestionResponse(questionId: "q3", value: AnswerValue.no, note: "", updatedAt: DateTime.utc(2026)),
    ]);
    expect(result.pillarPercents["p1"], 100); // q2 excluded
    expect(result.pillarPercents["p2"], 0);
    expect(result.overallPercent, 60); // 100*0.6 + 0*0.4
    expect(result.overallBand, SeverityLevel.high); // Developing 40-69
  });

  test("scorer handles divide-by-zero safely", () {
    final result = scorer.calculate(pillars: pillars, questions: const [], responses: const []);
    expect(result.overallPercent, 0);
    expect(result.pillarPercents["p1"], 0);
  });

  test("gap detector ranks no/partial by severity and risk", () {
    final gaps = detector.detect(pillars: pillars, questions: questions, responses: [
      QuestionResponse(questionId: "q1", value: AnswerValue.no, note: "", updatedAt: DateTime.utc(2026)),
      QuestionResponse(questionId: "q2", value: AnswerValue.partial, note: "", updatedAt: DateTime.utc(2026)),
      QuestionResponse(questionId: "q3", value: AnswerValue.yes, note: "", updatedAt: DateTime.utc(2026)),
    ]);
    expect(gaps.length, 2);
    expect(gaps.first.questionId, "q1"); // higher risk + no
    expect(gaps.first.severity, SeverityLevel.critical);
  });

  test("checklist generator dedupes by session+question and respects selection", () {
    final gaps = detector.detect(pillars: pillars, questions: questions, responses: [
      QuestionResponse(questionId: "q1", value: AnswerValue.no, note: "", updatedAt: DateTime.utc(2026)),
      QuestionResponse(questionId: "q2", value: AnswerValue.partial, note: "", updatedAt: DateTime.utc(2026)),
    ]);
    final now = DateTime.utc(2026, 1, 1);
    final first = generator.generate(sessionId: "s1", gaps: gaps, pillars: pillars, now: now);
    expect(first.length, 2);
    final second = generator.generate(sessionId: "s1", gaps: gaps, pillars: pillars, now: now, existing: first);
    expect(second.length, 0);
    final selected = generator.generate(sessionId: "s1", gaps: gaps, pillars: pillars, now: now, selectedQuestionIds: {"q2"});
    expect(selected.length, 1);
    expect(selected.single.sourceQuestionId, "q2");
  });
}
