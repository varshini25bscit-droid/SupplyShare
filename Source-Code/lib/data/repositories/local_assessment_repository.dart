import '../../core/constants/app_constants.dart';
import '../../domain/models/models.dart';
import '../services/storage_service.dart';
import 'repository_interfaces.dart';

class LocalAssessmentRepository implements AssessmentRepository {
  final StorageService storage;
  LocalAssessmentRepository(this.storage);

  static const _key = AppConstants.storageKey;

  Future<Map<String, dynamic>> _root() async {
    final data = await storage.readJson(_key);
    if (data == null) {
      return {
        'schemaVersion': AppConstants.schemaVersion,
        'sessions': <dynamic>[],
        'checklist': <dynamic>[],
      };
    }
    final version = (data['schemaVersion'] as num?)?.toInt() ?? 0;
    if (version != AppConstants.schemaVersion) {
      // Safe migration/reset for unknown/corrupt schema.
      return {
        'schemaVersion': AppConstants.schemaVersion,
        'sessions': (data['sessions'] is List) ? data['sessions'] : <dynamic>[],
        'checklist': (data['checklist'] is List) ? data['checklist'] : <dynamic>[],
      };
    }
    return {
      'schemaVersion': AppConstants.schemaVersion,
      'sessions': (data['sessions'] is List) ? data['sessions'] : <dynamic>[],
      'checklist': (data['checklist'] is List) ? data['checklist'] : <dynamic>[],
    };
  }

  Future<void> _writeRoot(Map<String, dynamic> root) async {
    await storage.writeJson(_key, root);
  }

  @override
  Future<List<AssessmentSession>> loadAll() async {
    final root = await _root();
    final list = (root['sessions'] as List?) ?? const [];
    final sessions = <AssessmentSession>[];
    for (final item in list) {
      if (item is Map) {
        try {
          final id = item['id'];
          if (id is! String || id.trim().isEmpty) continue;
          sessions.add(AssessmentSession.fromJson(item.cast<String, dynamic>()));
        } catch (_) {
          // skip corrupted entry
        }
      }
    }
    sessions.sort((a, b) => b.updatedAt.compareTo(a.updatedAt));
    return sessions;
  }

  @override
  Future<void> saveAll(List<AssessmentSession> sessions) async {
    final root = await _root();
    root['sessions'] = sessions.map((s) => s.toJson()).toList();
    root['schemaVersion'] = AppConstants.schemaVersion;
    await _writeRoot(root);
  }

  @override
  Future<AssessmentSession?> getById(String id) async {
    final all = await loadAll();
    for (final s in all) {
      if (s.id == id) return s;
    }
    return null;
  }

  @override
  Future<void> upsert(AssessmentSession session) async {
    final all = await loadAll();
    final idx = all.indexWhere((s) => s.id == session.id);
    if (idx >= 0) {
      all[idx] = session;
    } else {
      all.add(session);
    }
    await saveAll(all);
  }

  @override
  Future<void> delete(String id) async {
    final all = await loadAll();
    all.removeWhere((s) => s.id == id);
    await saveAll(all);
  }

  @override
  Future<AssessmentSession?> getActiveDraft() async {
    final all = await loadAll();
    for (final s in all) {
      if (s.status != AssessmentStatus.completed) return s;
    }
    return null;
  }
}
