import 'package:flutter_test/flutter_test.dart';

import 'package:supplyshare/data/storage/local_storage.dart';
import 'package:supplyshare/models/supply_item.dart';
import 'package:supplyshare/services/share_log_service.dart';

void main() {
  group('ShareLogService', () {
    test('records share entries, totals units, and persists offline', () async {
      final storage = InMemoryLocalStorage();
      final service = ShareLogService(storage: storage);

      await service.recordShare(
        supplyName: 'Water',
        quantityShared: 3,
        unit: 'bottles',
        recipientNote: 'Block B',
      );
      await service.recordShare(
        supplyName: 'Bandages',
        quantityShared: 2,
        unit: 'packs',
      );

      expect(service.totalUnitsShared, 5);
      expect(service.entries.length, 2);

      final reloaded = ShareLogService(storage: storage);
      await reloaded.load();
      expect(reloaded.totalUnitsShared, 5);
    });

    test('formats available supply summary cleanly', () {
      final summary = ShareLogService.formatAvailableSummary(const [
        SupplyItem(
          id: '1',
          name: 'Water',
          quantity: 6,
          unit: 'L',
          category: 'Water',
        ),
        SupplyItem(
          id: '2',
          name: 'Torch',
          quantity: 1,
          isAvailable: false,
        ),
      ]);

      expect(summary, contains('Water: 6 L (Water, Sealed)'));
      expect(summary, isNot(contains('Torch')));
    });
  });
}
