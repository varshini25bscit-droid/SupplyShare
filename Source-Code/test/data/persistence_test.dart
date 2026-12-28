import 'package:flutter_test/flutter_test.dart';

import 'package:supplyshare/data/repositories/checklist_repository.dart';
import 'package:supplyshare/data/repositories/supply_repository.dart';
import 'package:supplyshare/data/storage/local_storage.dart';
import 'package:supplyshare/models/checklist_item.dart';
import 'package:supplyshare/models/supply_item.dart';

void main() {
  group('PersistentSupplyRepository', () {
    test('saves and reloads supplies from LocalStorage', () async {
      final storage = InMemoryLocalStorage();
      final repo1 = PersistentSupplyRepository(storage: storage);
      repo1.add(const SupplyItem(id: 's1', name: 'Water', quantity: 6, unit: 'L'));
      await repo1.save();

      final repo2 = PersistentSupplyRepository(storage: storage);
      await repo2.load();
      expect(repo2.getAll(), [
        const SupplyItem(id: 's1', name: 'Water', quantity: 6, unit: 'L'),
      ]);

      repo2.update(
        const SupplyItem(id: 's1', name: 'Water', quantity: 4, unit: 'L'),
      );
      expect(repo2.getAll().single.quantity, 4);
    });
  });

  group('PersistentChecklistRepository', () {
    test('saves and reloads checklist items from LocalStorage', () async {
      final storage = InMemoryLocalStorage();
      final repo1 = PersistentChecklistRepository(storage: storage);
      repo1.add(const ChecklistItem(id: 'c-custom', title: 'Radio', category: 'Safety'));
      await repo1.save();

      final repo2 = PersistentChecklistRepository(storage: storage);
      await repo2.load();
      expect(repo2.getAll().any((item) => item.id == 'c-custom'), isTrue);
    });
  });
}
