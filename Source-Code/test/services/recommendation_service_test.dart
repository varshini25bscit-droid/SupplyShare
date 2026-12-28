import 'package:flutter_test/flutter_test.dart';

import 'package:supplyshare/models/assessment_record.dart';
import 'package:supplyshare/models/checklist_item.dart';
import 'package:supplyshare/models/priority_recommendation.dart';
import 'package:supplyshare/models/supply_item.dart';
import 'package:supplyshare/services/recommendation_service.dart';

void main() {
  group('RecommendationService', () {
    const service = RecommendationService();

    test('prioritizes missing initial assessment and pending checklist', () {
      final recs = service.generate(
        latestAssessment: null,
        checklistItems: const [
          ChecklistItem(id: '1', title: 'Water', isDone: false),
          ChecklistItem(id: '2', title: 'Flashlight', isDone: false),
          ChecklistItem(id: '3', title: 'Food', isDone: false),
        ],
        supplies: const [],
      );

      expect(recs.first.id, 'rec-initial-assessment');
      expect(recs.first.priority, RecommendationPriority.high);
      expect(recs.any((r) => r.id == 'rec-checklist-pending'), isTrue);
      expect(recs.any((r) => r.id == 'rec-supplies-empty'), isTrue);
    });

    test('surfaces assessment gaps and low-stock supply alerts in priority order', () {
      final recs = service.generate(
        latestAssessment: AssessmentRecord(
          id: 'a1',
          timestamp: DateTime.utc(2026, 12, 28),
          scorePercent: 60,
          answers: const [false, true, false, true, true],
          categoryScores: const {
            'Water': 0,
            'Health': 100,
            'Safety': 0,
            'Food': 100,
            'Sharing': 100,
          },
        ),
        checklistItems: const [
          ChecklistItem(id: '1', title: 'Water', isDone: true),
        ],
        supplies: const [
          SupplyItem(id: 's1', name: 'Batteries', quantity: 1),
        ],
      );

      expect(recs.first.id, 'rec-gap-water');
      expect(recs.first.priority, RecommendationPriority.high);
      expect(recs.any((r) => r.id == 'rec-gap-safety'), isTrue);
      expect(recs.any((r) => r.id == 'rec-supplies-low'), isTrue);
    });
  });
}
