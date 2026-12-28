import 'package:flutter_test/flutter_test.dart';

import 'package:supplyshare/models/supply_item.dart';
import 'package:supplyshare/services/supply_service.dart';

void main() {
  group('SupplyService', () {
    late SupplyService service;

    setUp(() {
      service = SupplyService();
    });

    test('adds, lists, filters, and removes items', () {
      const available = SupplyItem(id: '1', name: 'Notebooks', quantity: 10);
      const unavailable = SupplyItem(
        id: '2',
        name: 'Markers',
        quantity: 0,
        isAvailable: false,
      );

      service.addItem(available);
      service.addItem(unavailable);

      expect(service.listItems(), [available, unavailable]);
      expect(service.listAvailableItems(), [available]);

      service.removeItem('1');
      expect(service.listItems(), [unavailable]);
    });

    test('rejects empty name or negative quantity', () {
      expect(
        () => service.addItem(
          const SupplyItem(id: '1', name: '   ', quantity: 1),
        ),
        throwsArgumentError,
      );
      expect(
        () => service.addItem(
          const SupplyItem(id: '2', name: 'Tape', quantity: -1),
        ),
        throwsArgumentError,
      );
    });
    test('searches and filters by query, category, and availability', () {
      service.addItem(
        const SupplyItem(
          id: '1',
          name: 'Bottled Water',
          quantity: 12,
          category: 'Water',
        ),
      );
      service.addItem(
        const SupplyItem(
          id: '2',
          name: 'Bandages',
          quantity: 5,
          category: 'Health',
          isAvailable: false,
        ),
      );

      expect(service.searchAndFilter(query: 'water').length, 1);
      expect(service.searchAndFilter(category: 'Health').length, 1);
      expect(
        service.searchAndFilter(category: 'Health', availableOnly: true),
        isEmpty,
      );
    });

    test('updates items, adjusts quantities, and counts low-stock items', () {
      service.addItem(
        const SupplyItem(id: '1', name: 'Flashlight', quantity: 2),
      );
      expect(service.lowStockCount, 1);

      service.adjustQuantity('1', 2);
      expect(service.listItems().single.quantity, 4);
      expect(service.lowStockCount, 0);

      service.adjustQuantity('1', -10);
      expect(service.listItems().single.quantity, 0);
      expect(service.listItems().single.isAvailable, isFalse);

      service.updateItem(
        const SupplyItem(
          id: '1',
          name: 'LED Flashlight',
          quantity: 5,
          category: 'Safety',
        ),
      );
      expect(service.listItems().single.name, 'LED Flashlight');
    });
  });
}
