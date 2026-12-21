import "../models/models.dart";

class ChecklistGenerator {
  const ChecklistGenerator();

  ChecklistPriority _priorityFor(SeverityLevel severity) {
    switch (severity) {
      case SeverityLevel.critical:
        return ChecklistPriority.critical;
      case SeverityLevel.high:
        return ChecklistPriority.high;
      case SeverityLevel.moderate:
        return ChecklistPriority.medium;
      case SeverityLevel.ready:
        return ChecklistPriority.low;
    }
  }

  /// Converts selected/all detected gaps into prioritized ChecklistItem records
  /// without creating duplicates for the same session + question.
  List<ChecklistItem> generate({
    required String sessionId,
    required List<MissingActionGap> gaps,
    required List<AssessmentPillar> pillars,
    required DateTime now,
    List<ChecklistItem> existing = const [],
    Set<String>? selectedQuestionIds,
  }) {
    final pillarName = {for (final p in pillars) p.id: p.title};
    final existingKeys = <String>{
      for (final item in existing)
        if (item.sourceSessionId == sessionId) "${item.sourceSessionId}::${item.sourceQuestionId}",
    };

    final result = <ChecklistItem>[];
    for (var i = 0; i < gaps.length; i++) {
      final gap = gaps[i];
      if (selectedQuestionIds != null && !selectedQuestionIds.contains(gap.questionId)) {
        continue;
      }
      final key = "$sessionId::${gap.questionId}";
      if (existingKeys.contains(key)) continue;
      existingKeys.add(key);
      result.add(ChecklistItem(
        id: "chk_${sessionId}_${gap.questionId}",
        sourceSessionId: sessionId,
        sourceQuestionId: gap.questionId,
        title: gap.recommendedAction,
        category: pillarName[gap.pillarId] ?? gap.pillarId,
        priority: _priorityFor(gap.severity),
        timeframe: gap.timeframe,
        notes: gap.rationale,
        isCompleted: false,
        createdAt: now.add(Duration(milliseconds: i)),
        completedAt: null,
      ));
    }

    result.sort((a, b) {
      final p = a.priority.index.compareTo(b.priority.index);
      if (p != 0) return p;
      return a.createdAt.compareTo(b.createdAt);
    });
    return result;
  }
}
