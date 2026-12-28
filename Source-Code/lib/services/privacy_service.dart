import '../data/storage/local_storage.dart';
import '../models/privacy_preferences.dart';

/// Manages local-only privacy preferences and safe on-device data clearing.
class PrivacyService {
  PrivacyService({
    LocalStorage? storage,
    this.storageKey = 'privacy_prefs_v1',
  }) : _storage = storage ?? InMemoryLocalStorage();

  final LocalStorage _storage;
  final String storageKey;
  PrivacyPreferences _preferences = const PrivacyPreferences();

  PrivacyPreferences get preferences => _preferences;

  Future<void> load() async {
    final data = await _storage.readJson(storageKey);
    if (data == null) return;
    _preferences = PrivacyPreferences.fromJson(data);
  }

  Future<void> updatePreferences(PrivacyPreferences next) async {
    _preferences = next;
    await _storage.writeJson(storageKey, next.toJson());
  }

  Future<void> clearAllLocalData() async {
    await _storage.clearAll();
    _preferences = const PrivacyPreferences();
  }
}
