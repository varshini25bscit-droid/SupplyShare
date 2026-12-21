import '../../domain/models/models.dart';

abstract class AssessmentRepository {
  Future<List<AssessmentSession>> loadAll();
  Future<void> saveAll(List<AssessmentSession> sessions);
  Future<AssessmentSession?> getById(String id);
  Future<void> upsert(AssessmentSession session);
  Future<void> delete(String id);
  Future<AssessmentSession?> getActiveDraft();
}

abstract class ChecklistRepository {
  Future<List<ChecklistItem>> loadAll();
  Future<void> saveAll(List<ChecklistItem> items);
  Future<void> upsert(ChecklistItem item);
  Future<void> delete(String id);
  Future<void> replaceForSession(String sessionId, List<ChecklistItem> items);
}

abstract class SettingsRepository {
  Future<AppSettings> load();
  Future<void> save(AppSettings settings);
}

class AppSettings {
  final bool darkMode;
  final bool hasSeenOnboarding;
  final String? activeDraftSessionId;
  final int schemaVersion;

  const AppSettings({
    required this.darkMode,
    required this.hasSeenOnboarding,
    required this.activeDraftSessionId,
    required this.schemaVersion,
  });

  factory AppSettings.defaults() => const AppSettings(
        darkMode: false,
        hasSeenOnboarding: false,
        activeDraftSessionId: null,
        schemaVersion: 1,
      );

  AppSettings copyWith({
    bool? darkMode,
    bool? hasSeenOnboarding,
    String? activeDraftSessionId,
    bool clearActiveDraft = false,
    int? schemaVersion,
  }) {
    return AppSettings(
      darkMode: darkMode ?? this.darkMode,
      hasSeenOnboarding: hasSeenOnboarding ?? this.hasSeenOnboarding,
      activeDraftSessionId:
          clearActiveDraft ? null : (activeDraftSessionId ?? this.activeDraftSessionId),
      schemaVersion: schemaVersion ?? this.schemaVersion,
    );
  }

  Map<String, dynamic> toJson() => {
        'darkMode': darkMode,
        'hasSeenOnboarding': hasSeenOnboarding,
        'activeDraftSessionId': activeDraftSessionId,
        'schemaVersion': schemaVersion,
      };

  factory AppSettings.fromJson(Map<String, dynamic> json) {
    return AppSettings(
      darkMode: json['darkMode'] as bool? ?? false,
      hasSeenOnboarding: json['hasSeenOnboarding'] as bool? ?? false,
      activeDraftSessionId: json['activeDraftSessionId'] as String?,
      schemaVersion: (json['schemaVersion'] as num?)?.toInt() ?? 1,
    );
  }
}
