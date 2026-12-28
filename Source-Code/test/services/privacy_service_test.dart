import 'package:flutter_test/flutter_test.dart';

import 'package:supplyshare/data/storage/local_storage.dart';
import 'package:supplyshare/models/privacy_preferences.dart';
import 'package:supplyshare/services/privacy_service.dart';

void main() {
  group('PrivacyService', () {
    test('loads, updates, and clears privacy preferences offline', () async {
      final storage = InMemoryLocalStorage();
      final service = PrivacyService(storage: storage);

      expect(service.preferences, const PrivacyPreferences());

      const updated = PrivacyPreferences(
        offlineOnlyMode: true,
        redactRecipientNotesInExports: false,
        confirmBeforeReset: false,
      );
      await service.updatePreferences(updated);

      final reloaded = PrivacyService(storage: storage);
      await reloaded.load();
      expect(reloaded.preferences, updated);

      await reloaded.clearAllLocalData();
      expect(reloaded.preferences, const PrivacyPreferences());
      expect(await storage.readJson(reloaded.storageKey), isNull);
    });
  });
}
