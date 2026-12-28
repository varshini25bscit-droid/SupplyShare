import '../data/repositories/supply_repository.dart';
import '../models/supply_item.dart';

/// Application service coordinating supply operations.
class SupplyService {
  SupplyService({SupplyRepository? repository})
      : _repository = repository ?? InMemorySupplyRepository();

  final SupplyRepository _repository;

  Future<void> load() async {
    final repo = _repository;
    if (repo is PersistentSupplyRepository) {
      await repo.load();
    }
  }

  Future<void> save() async {
    final repo = _repository;
    if (repo is PersistentSupplyRepository) {
      await repo.save();
    }
  }

  List<SupplyItem> listItems() => _repository.getAll();

  List<SupplyItem> listAvailableItems() {
    return _repository.getAll().where((item) => item.isAvailable).toList();
  }

  List<SupplyItem> searchAndFilter({
    String query = '',
    String? category,
    bool availableOnly = false,
  }) {
    final normalized = query.trim().toLowerCase();
    return _repository.getAll().where((item) {
      if (availableOnly && !item.isAvailable) return false;
      if (category != null && category != 'All' && item.category != category) {
        return false;
      }
      if (normalized.isNotEmpty &&
          !item.name.toLowerCase().contains(normalized) &&
          !item.category.toLowerCase().contains(normalized)) {
        return false;
      }
      return true;
    }).toList(growable: false);
  }

  int get lowStockCount =>
      _repository.getAll().where((item) => item.quantity <= 2).length;

  void addItem(SupplyItem item) {
    if (item.name.trim().isEmpty) {
      throw ArgumentError.value(item.name, 'name', 'Must not be empty.');
    }
    if (item.quantity < 0) {
      throw ArgumentError.value(item.quantity, 'quantity', 'Must be >= 0.');
    }
    _repository.add(item);
  }

  void updateItem(SupplyItem item) {
    if (item.name.trim().isEmpty) {
      throw ArgumentError.value(item.name, 'name', 'Must not be empty.');
    }
    if (item.quantity < 0) {
      throw ArgumentError.value(item.quantity, 'quantity', 'Must be >= 0.');
    }
    _repository.update(item);
  }

  void adjustQuantity(String id, int delta) {
    final match = _repository.getAll().where((item) => item.id == id);
    if (match.isEmpty) return;
    final current = match.first;
    final nextQty = (current.quantity + delta).clamp(0, 999999);
    _repository.update(
      current.copyWith(
        quantity: nextQty,
        isAvailable: nextQty > 0 ? current.isAvailable : false,
      ),
    );
  }

  void toggleAvailability(String id) {
    final items = _repository.getAll();
    final match = items.where((item) => item.id == id);
    if (match.isEmpty) return;
    final current = match.first;
    _repository.update(current.copyWith(isAvailable: !current.isAvailable));
  }

  void removeItem(String id) => _repository.removeById(id);

  void clearAll() {
    final ids = _repository.getAll().map((item) => item.id).toList();
    for (final id in ids) {
      _repository.removeById(id);
    }
  }
}
