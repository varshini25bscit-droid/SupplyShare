import '../../models/supply_item.dart';
import '../storage/local_storage.dart';

/// Data-layer contract for managing [SupplyItem] records.
abstract interface class SupplyRepository {
  List<SupplyItem> getAll();
  void add(SupplyItem item);
  void update(SupplyItem item);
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
  void update(SupplyItem item) {
    final index = _items.indexWhere((existing) => existing.id == item.id);
    if (index != -1) {
      _items[index] = item;
    }
  }

  @override
  void removeById(String id) {
    _items.removeWhere((item) => item.id == id);
  }
}

/// [LocalStorage]-backed implementation of [SupplyRepository] for offline persistence.
class PersistentSupplyRepository implements SupplyRepository {
  PersistentSupplyRepository({
    required this.storage,
    this.storageKey = 'supplies_v1',
  });

  final LocalStorage storage;
  final String storageKey;
  final List<SupplyItem> _items = <SupplyItem>[];

  Future<void> load() async {
    final data = await storage.readJson(storageKey);
    if (data == null) return;
    final rawList = data['items'];
    if (rawList is! List) return;
    _items
      ..clear()
      ..addAll(
        rawList
            .whereType<Map<String, dynamic>>()
            .map(SupplyItem.fromJson)
            .where((item) => item.id.isNotEmpty),
      );
  }

  Future<void> save() async {
    await storage.writeJson(storageKey, <String, dynamic>{
      'items': _items.map((item) => item.toJson()).toList(growable: false),
    });
  }

  @override
  List<SupplyItem> getAll() => List<SupplyItem>.unmodifiable(_items);

  @override
  void add(SupplyItem item) {
    _items.add(item);
  }

  @override
  void update(SupplyItem item) {
    final index = _items.indexWhere((existing) => existing.id == item.id);
    if (index != -1) {
      _items[index] = item;
    }
  }

  @override
  void removeById(String id) {
    _items.removeWhere((item) => item.id == id);
  }
}
