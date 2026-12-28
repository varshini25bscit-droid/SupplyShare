import 'package:flutter_test/flutter_test.dart';

import 'package:supplyshare/data/storage/local_storage.dart';
import 'package:supplyshare/services/assessment_service.dart';

void main() {
  group('AssessmentService', () {
    test('records assessments, computes delta, and persists history', () async {
      final storage = InMemoryLocalStorage();
      final service = AssessmentService(storage: storage);

      final first = await service.recordAssessment(
        answers: const [true, true, false, false, false],
        timestamp: DateTime.utc(2026, 12, 28, 9, 0),
      );
      expect(first.scorePercent, 40);
      expect(service.scoreDeltaFromPrevious, isNull);

      final second = await service.recordAssessment(
        answers: const [true, true, true, true, false],
        timestamp: DateTime.utc(2026, 12, 28, 10, 0),
      );
      expect(second.scorePercent, 80);
      expect(service.scoreDeltaFromPrevious, 40);
      expect(service.latest?.id, second.id);

      final reloaded = AssessmentService(storage: storage);
      await reloaded.load();
      expect(reloaded.history.length, 2);
      expect(reloaded.latest?.scorePercent, 80);
      expect(reloaded.latest?.categoryScores['Water'], 100);
      expect(reloaded.latest?.categoryScores['Sharing'], 0);
    });
  });
}
