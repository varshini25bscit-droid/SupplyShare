import '../../core/constants/app_constants.dart';
import '../services/storage_service.dart';
import 'repository_interfaces.dart';

class LocalSettingsRepository implements SettingsRepository {
  final StorageService storage;
  LocalSettingsRepository(this.storage);

  @override
  Future<AppSettings> load() async {
    final data = await storage.readJson(AppConstants.settingsKey);
    if (data == null) return AppSettings.defaults();
    try {
      final settings = AppSettings.fromJson(data);
      if (settings.schemaVersion != AppConstants.schemaVersion) {
        return settings.copyWith(schemaVersion: AppConstants.schemaVersion);
      }
      return settings;
    } catch (_) {
      return AppSettings.defaults();
    }
  }

  @override
  Future<void> save(AppSettings settings) async {
    await storage.writeJson(AppConstants.settingsKey, settings.toJson());
  }
}
