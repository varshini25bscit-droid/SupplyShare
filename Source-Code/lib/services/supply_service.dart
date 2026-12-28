import '../data/repositories/supply_repository.dart';
import '../models/supply_item.dart';

/// Application service coordinating supply operations.
class SupplyService {
  SupplyService({SupplyRepository? repository})
      : _repository = repository ?? InMemorySupplyRepository();

  final SupplyRepository _repository;

  List<SupplyItem> listItems() => _repository.getAll();

  List<SupplyItem> listAvailableItems() {
    return _repository.getAll().where((item) => item.isAvailable).toList();
  }

  void addItem(SupplyItem item) {
    if (item.name.trim().isEmpty) {
      throw ArgumentError.value(item.name, 'name', 'Must not be empty.');
    }
    if (item.quantity < 0) {
      throw ArgumentError.value(item.quantity, 'quantity', 'Must be >= 0.');
    }
    _repository.add(item);
  }

  void removeItem(String id) => _repository.removeById(id);
}
