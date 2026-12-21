import "package:flutter/material.dart";
import "package:uuid/uuid.dart";

import "../data/repositories/repository_interfaces.dart";
import "../domain/models/models.dart";

enum ChecklistStatusFilter { all, open, done }

class ChecklistState extends ChangeNotifier {
  final ChecklistRepository repo;
  static const _uuid = Uuid();

  List<ChecklistItem> _items = [];
  bool _loading = false;
  String _search = "";
  ChecklistStatusFilter _status = ChecklistStatusFilter.all;
  final Set<ChecklistPriority> _priorities = {};
  final Set<String> _categories = {};

  ChecklistState({required this.repo});

  List<ChecklistItem> get items => List.unmodifiable(_items);
  bool get loading => _loading;
  int get openCount => _items.where((e) => !e.isCompleted).length;
  int get completedCount => _items.where((e) => e.isCompleted).length;
  int get criticalRemaining => _items.where((e) => !e.isCompleted && e.priority == ChecklistPriority.critical).length;
  List<String> get allCategories => _items.map((e) => e.category).toSet().where((e) => e.trim().isNotEmpty).toList()..sort();
  String get search => _search;
  ChecklistStatusFilter get statusFilter => _status;
  Set<ChecklistPriority> get priorityFilters => Set.unmodifiable(_priorities);
  Set<String> get categoryFilters => Set.unmodifiable(_categories);

  List<ChecklistItem> get filtered {
    final query = _search.trim().toLowerCase();
    return _items.where((item) {
      if (_status == ChecklistStatusFilter.open && item.isCompleted) return false;
      if (_status == ChecklistStatusFilter.done && !item.isCompleted) return false;
      if (_priorities.isNotEmpty && !_priorities.contains(item.priority)) return false;
      if (_categories.isNotEmpty && !_categories.contains(item.category)) return false;
      if (query.isNotEmpty &&
          !item.title.toLowerCase().contains(query) &&
          !item.notes.toLowerCase().contains(query)) {
        return false;
      }
      return true;
    }).toList();
  }

  Future<void> resetAfterDataClear() async {
    _items = const [];
    clearFilters();
    notifyListeners();
  }

  Future<void> load() async {
    _loading = true;
    notifyListeners();
    try {
      _items = await repo.loadAll();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  void setSearch(String value) {
    _search = value;
    notifyListeners();
  }

  void setStatus(ChecklistStatusFilter value) {
    _status = value;
    notifyListeners();
  }

  void togglePriority(ChecklistPriority priority) {
    if (!_priorities.remove(priority)) _priorities.add(priority);
    notifyListeners();
  }

  void toggleCategory(String category) {
    if (!_categories.remove(category)) _categories.add(category);
    notifyListeners();
  }

  void clearFilters() {
    _search = "";
    _status = ChecklistStatusFilter.all;
    _priorities.clear();
    _categories.clear();
    notifyListeners();
  }

  Future<void> toggleComplete(String id) async {
    final idx = _items.indexWhere((e) => e.id == id);
    if (idx < 0) return;
    final item = _items[idx];
    final now = DateTime.now();
    final updated = item.copyWith(
      isCompleted: !item.isCompleted,
      completedAt: item.isCompleted ? null : now,
      clearCompletedAt: item.isCompleted,
    );
    await repo.upsert(updated);
    _items[idx] = updated;
    notifyListeners();
  }

  Future<ChecklistItem> addCustom({
    required String title,
    required String category,
    required ChecklistPriority priority,
    required String timeframe,
    required String notes,
  }) async {
    final now = DateTime.now();
    final item = ChecklistItem(
      id: _uuid.v4(),
      sourceSessionId: "custom",
      sourceQuestionId: "custom",
      title: title.trim(),
      category: category.trim().isEmpty ? "General" : category.trim(),
      priority: priority,
      timeframe: timeframe.trim().isEmpty ? "Anytime" : timeframe.trim(),
      notes: notes.trim(),
      isCompleted: false,
      createdAt: now,
      completedAt: null,
    );
    await repo.upsert(item);
    _items.add(item);
    _sort();
    notifyListeners();
    return item;
  }

  Future<void> update(ChecklistItem item) async {
    final idx = _items.indexWhere((e) => e.id == item.id);
    if (idx < 0) return;
    await repo.upsert(item);
    _items[idx] = item;
    _sort();
    notifyListeners();
  }

  Future<ChecklistItem?> delete(String id) async {
    final idx = _items.indexWhere((e) => e.id == id);
    if (idx < 0) return null;
    final removed = _items.removeAt(idx);
    await repo.delete(id);
    notifyListeners();
    return removed;
  }

  Future<void> restore(ChecklistItem item) async {
    await repo.upsert(item);
    _items.add(item);
    _sort();
    notifyListeners();
  }

  void _sort() {
    _items.sort((a, b) {
      if (a.isCompleted != b.isCompleted) return a.isCompleted ? 1 : -1;
      final p = a.priority.index.compareTo(b.priority.index);
      if (p != 0) return p;
      return a.createdAt.compareTo(b.createdAt);
    });
  }
}
