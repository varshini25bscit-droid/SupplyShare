import '../data/repositories/checklist_repository.dart';
import '../models/checklist_item.dart';

/// Application service managing saved preparedness checklist items.
class ChecklistService {
  ChecklistService({ChecklistRepository? repository})
      : _repository = repository ?? InMemoryChecklistRepository();

  final ChecklistRepository _repository;

  List<ChecklistItem> listItems() => _repository.getAll();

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

  void addItem(String title, {String category = 'General'}) {
    final trimmed = title.trim();
    if (trimmed.isEmpty) {
      throw ArgumentError.value(title, 'title', 'Must not be empty.');
    }
    final id = 'chk-${DateTime.now().microsecondsSinceEpoch}';
    _repository.add(
      ChecklistItem(
        id: id,
        title: trimmed,
        category: category.trim().isEmpty ? 'General' : category.trim(),
      ),
    );
  }

  void removeItem(String id) => _repository.removeById(id);
}
