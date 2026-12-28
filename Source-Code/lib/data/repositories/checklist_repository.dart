import '../../models/checklist_item.dart';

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
          initialItems ?? _defaultItems,
        );

  static const List<ChecklistItem> _defaultItems = [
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
