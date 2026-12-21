import "package:flutter_test/flutter_test.dart";
import "package:supply_share/domain/models/models.dart";

void main() {
  test("AssessmentPillar json round trip", () {
    const pillar = AssessmentPillar(
      id: "p1",
      title: "Food & Water",
      description: "desc",
      focusTag: FocusTag.readiness,
      weight: 0.3,
      iconKey: "water",
    );
    final back = AssessmentPillar.fromJson(pillar.toJson());
    expect(back.id, pillar.id);
    expect(back.title, pillar.title);
    expect(back.focusTag, FocusTag.readiness);
    expect(back.weight, 0.3);
  });

  test("QuestionResponse and session json round trip", () {
    final now = DateTime.utc(2026, 1, 2, 3, 4, 5);
    final resp = QuestionResponse(
      questionId: "q1",
      value: AnswerValue.partial,
      note: "need more",
      updatedAt: now,
    );
    final session = AssessmentSession(
      id: "s1",
      title: "Baseline",
      createdAt: now,
      updatedAt: now,
      completedAt: null,
      status: AssessmentStatus.inProgress,
      responses: [resp],
      summarySnapshot: null,
    );
    final back = AssessmentSession.fromJson(session.toJson());
    expect(back.id, "s1");
    expect(back.responses.single.value, AnswerValue.partial);
    expect(back.status, AssessmentStatus.inProgress);
  });

  test("ChecklistItem json round trip", () {
    final now = DateTime.utc(2026, 1, 2);
    final item = ChecklistItem(
      id: "c1",
      sourceSessionId: "s1",
      sourceQuestionId: "q1",
      title: "Store water",
      category: "Food & Water",
      priority: ChecklistPriority.high,
      timeframe: "This week",
      notes: "",
      isCompleted: false,
      createdAt: now,
      completedAt: null,
    );
    final back = ChecklistItem.fromJson(item.toJson());
    expect(back.priority, ChecklistPriority.high);
    expect(back.isCompleted, false);
    expect(back.title, "Store water");
  });
}
