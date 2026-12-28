import 'package:flutter_test/flutter_test.dart';

import 'package:supplyshare/services/checklist_service.dart';

void main() {
  group('ChecklistService', () {
    late ChecklistService service;

    setUp(() {
      service = ChecklistService();
    });

    test('provides starter items and toggles completion ratio', () {
      expect(service.totalCount, 5);
      expect(service.completedCount, 2);
      expect(service.completionRatio, closeTo(0.4, 0.001));

      final pending = service.listItems().firstWhere((item) => !item.isDone);
      service.toggleItem(pending.id);

      expect(service.completedCount, 3);
      expect(service.completionRatio, closeTo(0.6, 0.001));
    });

    test('adds and removes items and rejects blank title', () {
      final before = service.totalCount;
      service.addItem('Spare blanket', category: 'Warmth');
      expect(service.totalCount, before + 1);

      final added = service.listItems().last;
      expect(added.title, 'Spare blanket');
      expect(added.category, 'Warmth');

      service.removeItem(added.id);
      expect(service.totalCount, before);

      expect(() => service.addItem('   '), throwsArgumentError);
    });

    test('filters by query, completion state, and high priority', () {
      service.addItem(
        'Emergency radio',
        category: 'Safety',
        isHighPriority: true,
      );

      expect(service.searchAndFilter(query: 'radio').length, 1);
      expect(service.searchAndFilter(highPriorityOnly: true).length, 1);
      expect(service.searchAndFilter(isDone: true).length, 2);
    });

    test('applies kit templates without duplicates and clears completed', () {
      final added = service.applyTemplate('First-Aid Kit');
      expect(added, 3);
      expect(service.applyTemplate('First-Aid Kit'), 0);

      final cleared = service.clearCompleted();
      expect(cleared, 2);
      expect(service.completedCount, 0);
    });
  });
}
