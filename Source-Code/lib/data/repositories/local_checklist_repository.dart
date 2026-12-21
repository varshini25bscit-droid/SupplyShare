import '../../core/constants/app_constants.dart';
import '../../domain/models/models.dart';
import '../services/storage_service.dart';
import 'repository_interfaces.dart';

class LocalChecklistRepository implements ChecklistRepository {
  final StorageService storage;
  LocalChecklistRepository(this.storage);

  static const _key = AppConstants.storageKey;

  Future<Map<String, dynamic>> _root() async {
    final data = await storage.readJson(_key);
    if (data == null || data is! Map<String, dynamic>) {
      return {
        'schemaVersion': AppConstants.schemaVersion,
        'sessions': <dynamic>[],
        'checklist': <dynamic>[],
      };
    }
    return {
      'schemaVersion': AppConstants.schemaVersion,
      'sessions': (data['sessions'] is List) ? data['sessions'] : <dynamic>[],
      'checklist': (data['checklist'] is List) ? data['checklist'] : <dynamic>[],
    };
  }

  Future<void> _writeRoot(Map<String, dynamic> root) async {
    root['schemaVersion'] = AppConstants.schemaVersion;
    await storage.writeJson(_key, root);
  }

  @override
  Future<List<ChecklistItem>> loadAll() async {
    final root = await _root();
    final list = (root['checklist'] as List?) ?? const [];
    final items = <ChecklistItem>[];
    for (final item in list) {
      if (item is Map) {
        try {
          items.add(ChecklistItem.fromJson(item.cast<String, dynamic>()));
        } catch (_) {}
      }
    }
    items.sort((a, b) {
      final p = a.priority.index.compareTo(b.priority.index);
      if (p != 0) return p;
      return a.createdAt.compareTo(b.createdAt);
    });
    return items;
  }

  @override
  Future<void> saveAll(List<ChecklistItem> items) async {
    final root = await _root();
    root['checklist'] = items.map((e) => e.toJson()).toList();
    await _writeRoot(root);
  }

  @override
  Future<void> upsert(ChecklistItem item) async {
    final all = await loadAll();
    final idx = all.indexWhere((e) => e.id == item.id);
    if (idx >= 0) {
      all[idx] = item;
    } else {
      all.add(item);
    }
    await saveAll(all);
  }

  @override
  Future<void> delete(String id) async {
    final all = await loadAll();
    all.removeWhere((e) => e.id == id);
    await saveAll(all);
  }

  @override
  Future<void> replaceForSession(String sessionId, List<ChecklistItem> items) async {
    final all = await loadAll();
    all.removeWhere((e) => e.sourceSessionId == sessionId);
    all.addAll(items);
    await saveAll(all);
  }
}
