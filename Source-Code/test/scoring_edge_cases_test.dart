import "package:flutter_test/flutter_test.dart";
import "package:supply_share/domain/models/models.dart";
import "package:supply_share/domain/services/services.dart";

void main() {
  const scorer = ReadinessScorer();
  const detector = GapDetector();

  const pillar = AssessmentPillar(id: "p1", title: "P1", description: "d", focusTag: FocusTag.readiness, weight: 1.0, iconKey: "x");
  const q1 = AssessmentQuestion(id: "q1", pillarId: "p1", prompt: "Q1", whyItMatters: "w", actionTip: "t", riskWeight: 3, suggestedAction: "a1", suggestedTimeframe: "Today");
  const q2 = AssessmentQuestion(id: "q2", pillarId: "p1", prompt: "Q2", whyItMatters: "w", actionTip: "t", riskWeight: 1, suggestedAction: "a2", suggestedTimeframe: "This week");

  test("all yes => 100 strong", () {
    final r = scorer.calculate(pillars: const [pillar], questions: const [q1, q2], responses: [
      QuestionResponse(questionId: "q1", value: AnswerValue.yes, note: "", updatedAt: DateTime.utc(2026)),
      QuestionResponse(questionId: "q2", value: AnswerValue.yes, note: "", updatedAt: DateTime.utc(2026)),
    ]);
    expect(r.overallPercent, 100);
    expect(r.overallBand, SeverityLevel.ready);
  });

  test("all no => 0 critical", () {
    final r = scorer.calculate(pillars: const [pillar], questions: const [q1, q2], responses: [
      QuestionResponse(questionId: "q1", value: AnswerValue.no, note: "", updatedAt: DateTime.utc(2026)),
      QuestionResponse(questionId: "q2", value: AnswerValue.no, note: "", updatedAt: DateTime.utc(2026)),
    ]);
    expect(r.overallPercent, 0);
    expect(r.overallBand, SeverityLevel.critical);
  });

  test("all N/A => 0 (safe, no divide-by-zero)", () {
    final r = scorer.calculate(pillars: const [pillar], questions: const [q1, q2], responses: [
      QuestionResponse(questionId: "q1", value: AnswerValue.notApplicable, note: "", updatedAt: DateTime.utc(2026)),
      QuestionResponse(questionId: "q2", value: AnswerValue.notApplicable, note: "", updatedAt: DateTime.utc(2026)),
    ]);
    expect(r.overallPercent, 0);
    expect(r.pillarPercents["p1"], 0);
  });

  test("mixed partial scoring is deterministic", () {
    final responses = [
      QuestionResponse(questionId: "q1", value: AnswerValue.partial, note: "", updatedAt: DateTime.utc(2026)), // 0.5*3
      QuestionResponse(questionId: "q2", value: AnswerValue.yes, note: "", updatedAt: DateTime.utc(2026)), // 1.0*1
    ];
    final r1 = scorer.calculate(pillars: const [pillar], questions: const [q1, q2], responses: responses);
    final r2 = scorer.calculate(pillars: const [pillar], questions: const [q1, q2], responses: responses);
    // earned = 1.5 + 1.0 = 2.5, max = 4.0 => 63
    expect(r1.overallPercent, 63);
    expect(r1.overallPercent, r2.overallPercent);
    expect(r1.overallBand, SeverityLevel.high);
  });

  test("single pillar and missing responses treated as N/A", () {
    final r = scorer.calculate(pillars: const [pillar], questions: const [q1, q2], responses: [
      QuestionResponse(questionId: "q1", value: AnswerValue.yes, note: "", updatedAt: DateTime.utc(2026)),
      // q2 missing => excluded
    ]);
    expect(r.overallPercent, 100);
  });

  test("gap ranking deterministic", () {
    final responses = [
      QuestionResponse(questionId: "q1", value: AnswerValue.no, note: "", updatedAt: DateTime.utc(2026)),
      QuestionResponse(questionId: "q2", value: AnswerValue.partial, note: "", updatedAt: DateTime.utc(2026)),
    ];
    final g1 = detector.detect(pillars: const [pillar], questions: const [q1, q2], responses: responses);
    final g2 = detector.detect(pillars: const [pillar], questions: const [q1, q2], responses: responses);
    expect(g1.map((g) => g.questionId).toList(), ["q1", "q2"]);
    expect(g1.map((g) => g.questionId).toList(), g2.map((g) => g.questionId).toList());
    expect(g1.first.severity.index <= g1.last.severity.index, true);
  });
}
