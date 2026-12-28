import '../data/repositories/checklist_repository.dart';
import '../models/checklist_item.dart';

/// Application service managing saved preparedness checklist items.
class ChecklistService {
  ChecklistService({ChecklistRepository? repository})
      : _repository = repository ?? InMemoryChecklistRepository();

  final ChecklistRepository _repository;

  Future<void> load() async {
    final repo = _repository;
    if (repo is PersistentChecklistRepository) {
      await repo.load();
    }
  }

  Future<void> save() async {
    final repo = _repository;
    if (repo is PersistentChecklistRepository) {
      await repo.save();
    }
  }

  List<ChecklistItem> listItems() => _repository.getAll();

  List<ChecklistItem> searchAndFilter({
    String query = '',
    bool? isDone,
    bool highPriorityOnly = false,
  }) {
    final normalized = query.trim().toLowerCase();
    return _repository.getAll().where((item) {
      if (isDone != null && item.isDone != isDone) return false;
      if (highPriorityOnly && !item.isHighPriority) return false;
      if (normalized.isNotEmpty &&
          !item.title.toLowerCase().contains(normalized) &&
          !item.category.toLowerCase().contains(normalized)) {
        return false;
      }
      return true;
    }).toList(growable: false);
  }

  int get completedCount => _repository.getAll().where((i) => i.isDone).length;

  int get totalCount => _repository.getAll().length;

  double get completionRatio {
    final total = totalCount;
    if (total == 0) return 0;
    return completedCount / total;
  }

  void toggleItem(String id) {
    final match = _repository.getAll().where((item) => item.id == id);
    if (match.isEmpty) return;
    final item = match.first;
    _repository.update(item.copyWith(isDone: !item.isDone));
  }

  static int _idCounter = 0;

  void addItem(
    String title, {
    String category = 'General',
    bool isHighPriority = false,
  }) {
    final trimmed = title.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError.value(title, 'title', 'Must not be empty.');
    }
    final id = 'chk-${DateTime.now().microsecondsSinceEpoch}-${_idCounter++}';
    _repository.add(
      ChecklistItem(
        id: id,
        title: trimmed,
        category: category.trim().isEmpty ? 'General' : category.trim(),
        isHighPriority: isHighPriority,
      ),
    );
  }

  void removeItem(String id) => _repository.removeById(id);

  int clearCompleted() {
    final doneIds = _repository
        .getAll()
        .where((item) => item.isDone)
        .map((item) => item.id)
        .toList(growable: false);
    for (final id in doneIds) {
      _repository.removeById(id);
    }
    return doneIds.length;
  }

  static const Map<String, List<({String title, String category, bool priority})>>
      templates = {
    '72-Hour Essentials': [
      (title: 'Clean drinking water (3-day supply)', category: 'Essentials', priority: true),
      (title: 'Non-perishable food staples', category: 'Essentials', priority: true),
      (title: 'Manual can opener', category: 'Essentials', priority: false),
    ],
    'First-Aid Kit': [
      (title: 'Adhesive bandages & sterile gauze', category: 'Health', priority: true),
      (title: 'Antiseptic wipes & ointment', category: 'Health', priority: true),
      (title: 'Personal prescription backup list', category: 'Health', priority: false),
    ],
    'Power Outage Kit': [
      (title: 'Flashlight and spare batteries', category: 'Safety', priority: true),
      (title: 'Charged portable power bank', category: 'Safety', priority: true),
      (title: 'Battery-powered radio', category: 'Safety', priority: false),
    ],
  };

  int applyTemplate(String templateName) {
    final entries = templates[templateName];
    if (entries == null) return 0;
    final existingTitles = _repository
        .getAll()
        .map((item) => item.title.trim().toLowerCase())
        .toSet();
    var added = 0;
    for (final entry in entries) {
      if (!existingTitles.contains(entry.title.toLowerCase())) {
        addItem(
          entry.title,
          category: entry.category,
          isHighPriority: entry.priority,
        );
        existingTitles.add(entry.title.toLowerCase());
        added++;
      }
    }
    return added;
  }

  void resetToDefaults() {
    final current = _repository.getAll().map((item) => item.id).toList();
    for (final id in current) {
      _repository.removeById(id);
    }
    for (final item in InMemoryChecklistRepository.defaultItems) {
      _repository.add(item);
    }
  }
}
