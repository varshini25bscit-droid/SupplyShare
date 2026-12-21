import "package:flutter_test/flutter_test.dart";
import "package:supply_share/data/seed/seed.dart";

void main() {
  test("seed has 6-7 pillars and 25-35 questions", () {
    expect(SeedData.pillars.length >= 6 && SeedData.pillars.length <= 7, true);
    expect(SeedData.questions.length >= 25 && SeedData.questions.length <= 35, true);
  });

  test("every question has required guidance fields and valid pillar", () {
    final pillarIds = SeedData.pillars.map((p) => p.id).toSet();
    for (final q in SeedData.questions) {
      expect(pillarIds.contains(q.pillarId), true, reason: q.id);
      expect(q.whyItMatters.trim().isNotEmpty, true, reason: q.id);
      expect(q.actionTip.trim().isNotEmpty, true, reason: q.id);
      expect(q.suggestedAction.trim().isNotEmpty, true, reason: q.id);
      expect(q.suggestedTimeframe.trim().isNotEmpty, true, reason: q.id);
      expect(q.riskWeight > 0, true, reason: q.id);
    }
  });

  test("resource guides count and tags present", () {
    expect(ResourceSeedData.guides.length >= 10 && ResourceSeedData.guides.length <= 12, true);
    for (final g in ResourceSeedData.guides) {
      expect(g.steps.isNotEmpty, true, reason: g.id);
      expect(g.safetyNote.trim().isNotEmpty, true, reason: g.id);
      expect(g.tags.isNotEmpty, true, reason: g.id);
    }
  });
}
