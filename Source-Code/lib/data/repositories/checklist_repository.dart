import '../../models/checklist_item.dart';
import '../storage/local_storage.dart';

/// Data-layer contract for managing saved [ChecklistItem] records.
abstract interface class ChecklistRepository {
  List<ChecklistItem> getAll();
  void add(ChecklistItem item);
  void update(ChecklistItem item);
  void removeById(String id);
}

/// Default in-memory implementation pre-populated with starter essentials.
class InMemoryChecklistRepository implements ChecklistRepository {
  InMemoryChecklistRepository({List<ChecklistItem>? initialItems})
      : _items = List<ChecklistItem>.from(
          initialItems ?? defaultItems,
        );

  static const List<ChecklistItem> defaultItems = [
    ChecklistItem(
      id: 'chk-water',
      title: 'Clean drinking water (3-day supply)',
      category: 'Essentials',
      isDone: true,
    ),
    ChecklistItem(
      id: 'chk-first-aid',
      title: 'First-aid kit checked & restocked',
      category: 'Health',
      isDone: true,
    ),
    ChecklistItem(
      id: 'chk-flashlight',
      title: 'Flashlight and spare batteries',
      category: 'Safety',
    ),
    ChecklistItem(
      id: 'chk-dry-food',
      title: 'Non-perishable food staples',
      category: 'Essentials',
    ),
    ChecklistItem(
      id: 'chk-contacts',
      title: 'Emergency contact list saved',
      category: 'Planning',
    ),
  ];

  final List<ChecklistItem> _items;

  @override
  List<ChecklistItem> getAll() => List<ChecklistItem>.unmodifiable(_items);

  @override
  void add(ChecklistItem item) {
    _items.add(item);
  }

  @override
  void update(ChecklistItem item) {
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

/// [LocalStorage]-backed implementation of [ChecklistRepository] for offline persistence.
class PersistentChecklistRepository implements ChecklistRepository {
  PersistentChecklistRepository({
    required this.storage,
    this.storageKey = 'checklist_v1',
  }) : _items = List<ChecklistItem>.from(InMemoryChecklistRepository.defaultItems);

  final LocalStorage storage;
  final String storageKey;
  final List<ChecklistItem> _items;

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
            .map(ChecklistItem.fromJson)
            .where((item) => item.id.isNotEmpty),
      );
  }

  Future<void> save() async {
    await storage.writeJson(storageKey, <String, dynamic>{
      'items': _items.map((item) => item.toJson()).toList(growable: false),
    });
  }

  @override
  List<ChecklistItem> getAll() => List<ChecklistItem>.unmodifiable(_items);

  @override
  void add(ChecklistItem item) {
    _items.add(item);
  }

  @override
  void update(ChecklistItem item) {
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
