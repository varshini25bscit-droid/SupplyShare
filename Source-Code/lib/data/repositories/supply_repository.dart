import '../../models/supply_item.dart';

/// Data-layer contract for managing [SupplyItem] records.
abstract interface class SupplyRepository {
  List<SupplyItem> getAll();
  void add(SupplyItem item);
  void removeById(String id);
}

/// Default in-memory implementation of [SupplyRepository].
class InMemorySupplyRepository implements SupplyRepository {
  final List<SupplyItem> _items = <SupplyItem>[];

  @override
  List<SupplyItem> getAll() => List<SupplyItem>.unmodifiable(_items);

  @override
  void add(SupplyItem item) {
    _items.add(item);
  }

  @override
  void removeById(String id) {
    _items.removeWhere((item) => item.id == id);
  }
}
