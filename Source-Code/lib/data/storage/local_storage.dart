import 'dart:convert';
import 'dart:io';

/// Contract for offline key-value JSON storage.
abstract interface class LocalStorage {
  Future<Map<String, dynamic>?> readJson(String key);
  Future<void> writeJson(String key, Map<String, dynamic> data);
  Future<void> delete(String key);
  Future<void> clearAll();
}

/// In-memory [LocalStorage] implementation useful for testing and fallback.
class InMemoryLocalStorage implements LocalStorage {
  final Map<String, String> _store = <String, String>{};

  @override
  Future<Map<String, dynamic>?> readJson(String key) async {
    final raw = _store[key];
    if (raw == null) return null;
    final decoded = jsonDecode(raw);
    if (decoded is Map<String, dynamic>) return decoded;
    return null;
  }

  @override
  Future<void> writeJson(String key, Map<String, dynamic> data) async {
    _store[key] = jsonEncode(data);
  }

  @override
  Future<void> delete(String key) async {
    _store.remove(key);
  }

  @override
  Future<void> clearAll() async {
    _store.clear();
  }
}

/// File-backed offline [LocalStorage] persisting JSON files in a directory.
class FileLocalStorage implements LocalStorage {
  FileLocalStorage({Directory? directory})
      : _directory = directory ??
            Directory('${Directory.systemTemp.path}/supplyshare_storage');

  final Directory _directory;

  File _fileForKey(String key) {
    final safeKey = key.replaceAll(RegExp(r'[^a-zA-Z0-9_-]'), '_');
    return File('${_directory.path}${Platform.pathSeparator}$safeKey.json');
  }

  @override
  Future<Map<String, dynamic>?> readJson(String key) async {
    try {
      final file = _fileForKey(key);
      if (!await file.exists()) return null;
      final raw = await file.readAsString();
      if (raw.trim().isEmpty) return null;
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) return decoded;
      return null;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<void> writeJson(String key, Map<String, dynamic> data) async {
    if (!await _directory.exists()) {
      await _directory.create(recursive: true);
    }
    final file = _fileForKey(key);
    await file.writeAsString(jsonEncode(data), flush: true);
  }

  @override
  Future<void> delete(String key) async {
    final file = _fileForKey(key);
    if (await file.exists()) {
      await file.delete();
    }
  }

  @override
  Future<void> clearAll() async {
    if (!await _directory.exists()) return;
    await for (final entity in _directory.list()) {
      if (entity is File && entity.path.endsWith('.json')) {
        await entity.delete();
      }
    }
  }
}
