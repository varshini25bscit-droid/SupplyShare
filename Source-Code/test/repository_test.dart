import "package:flutter_test/flutter_test.dart";
import "package:supply_share/data/repositories/local_assessment_repository.dart";
import "package:supply_share/data/repositories/local_checklist_repository.dart";
import "package:supply_share/data/repositories/local_settings_repository.dart";
import "package:supply_share/data/repositories/repository_interfaces.dart";
import "package:supply_share/data/services/storage_service.dart";
import "package:supply_share/domain/models/models.dart";

class FakeStorageService extends StorageService {
  final Map<String, Map<String, dynamic>> store = {};
  bool throwOnRead = false;

  @override
  Future<Map<String, dynamic>?> readJson(String key) async {
    if (throwOnRead) throw Exception("boom");
    final v = store[key];
    if (v == null) return null;
    return Map<String, dynamic>.from(v);
  }

  @override
  Future<void> writeJson(String key, Map<String, dynamic> value) async {
    store[key] = Map<String, dynamic>.from(value);
  }

  @override
  Future<void> remove(String key) async {
    store.remove(key);
  }
}

AssessmentSession _session(String id, {AssessmentStatus status = AssessmentStatus.inProgress, DateTime? updatedAt}) {
  final t = updatedAt ?? DateTime.utc(2026, 1, 1);
  return AssessmentSession(
    id: id,
    title: "Session $id",
    createdAt: t,
    updatedAt: t,
    completedAt: status == AssessmentStatus.completed ? t : null,
    status: status,
    responses: const [],
    summarySnapshot: null,
  );
}

ChecklistItem _item(String id, {String sessionId = "s1", String questionId = "q1", ChecklistPriority priority = ChecklistPriority.medium, bool done = false}) {
  return ChecklistItem(
    id: id,
    sourceSessionId: sessionId,
    sourceQuestionId: questionId,
    title: "Do $id",
    category: "Cat",
    priority: priority,
    timeframe: "Today",
    notes: "",
    isCompleted: done,
    createdAt: DateTime.utc(2026, 1, 1),
    completedAt: done ? DateTime.utc(2026, 1, 2) : null,
  );
}

void main() {
  group("LocalAssessmentRepository", () {
    test("CRUD and draft lookup", () async {
      final storage = FakeStorageService();
      final repo = LocalAssessmentRepository(storage);
      expect(await repo.loadAll(), isEmpty);

      await repo.upsert(_session("s1", updatedAt: DateTime.utc(2026, 1, 1)));
      await repo.upsert(_session("s2", status: AssessmentStatus.completed, updatedAt: DateTime.utc(2026, 1, 2)));
      final all = await repo.loadAll();
      expect(all.length, 2);
      expect(all.first.id, "s2"); // sorted by updated desc

      final draft = await repo.getActiveDraft();
      expect(draft?.id, "s1");

      final got = await repo.getById("s1");
      expect(got?.title, "Session s1");

      await repo.upsert(_session("s1").copyWith(title: "Updated"));
      expect((await repo.getById("s1"))?.title, "Updated");

      await repo.delete("s1");
      expect(await repo.getById("s1"), isNull);
      expect((await repo.loadAll()).length, 1);
    });

    test("recovers from corrupted/missing data safely", () async {
      final storage = FakeStorageService();
      final repo = LocalAssessmentRepository(storage);
      // corrupted payload
      storage.store["supplyshare_store_v1"] = {"schemaVersion": 999, "sessions": "bad", "checklist": []};
      final all = await repo.loadAll();
      expect(all, isEmpty);
      // can still write after corrupt read
      await repo.upsert(_session("s3"));
      expect((await repo.loadAll()).length, 1);
    });

    test("skips corrupted session entries", () async {
      final storage = FakeStorageService();
      final repo = LocalAssessmentRepository(storage);
      storage.store["supplyshare_store_v1"] = {
        "schemaVersion": 1,
        "sessions": [
          {"id": "ok", "title": "Ok", "createdAt": "2026-01-01T00:00:00Z", "updatedAt": "2026-01-01T00:00:00Z", "status": "draft", "responses": []},
          {"bad": true},
          42,
        ],
        "checklist": [],
      };
      final all = await repo.loadAll();
      expect(all.map((e) => e.id).toList(), ["ok"]);
    });
  });

  group("LocalChecklistRepository", () {
    test("CRUD and replaceForSession", () async {
      final storage = FakeStorageService();
      final repo = LocalChecklistRepository(storage);
      await repo.upsert(_item("c1", sessionId: "s1", questionId: "q1"));
      await repo.upsert(_item("c2", sessionId: "s1", questionId: "q2", priority: ChecklistPriority.critical));
      await repo.upsert(_item("c3", sessionId: "s2", questionId: "q1"));
      var all = await repo.loadAll();
      expect(all.length, 3);
      expect(all.first.id, "c2"); // critical first

      await repo.replaceForSession("s1", [_item("c4", sessionId: "s1", questionId: "q9")]);
      all = await repo.loadAll();
      expect(all.any((e) => e.id == "c1"), false);
      expect(all.any((e) => e.id == "c2"), false);
      expect(all.any((e) => e.id == "c3"), true);
      expect(all.any((e) => e.id == "c4"), true);

      await repo.delete("c3");
      expect((await repo.loadAll()).length, 1);
    });

    test("corrupted storage yields empty and recovers", () async {
      final storage = FakeStorageService();
      final repo = LocalChecklistRepository(storage);
      storage.store["supplyshare_store_v1"] = {"schemaVersion": 1, "sessions": [], "checklist": "bad"};
      expect(await repo.loadAll(), isEmpty);
      await repo.upsert(_item("c9"));
      expect((await repo.loadAll()).length, 1);
    });
  });

  group("LocalSettingsRepository", () {
    test("defaults, save/load, corrupt recovery", () async {
      final storage = FakeStorageService();
      final repo = LocalSettingsRepository(storage);
      final def = await repo.load();
      expect(def.darkMode, false);
      expect(def.schemaVersion, 1);

      await repo.save(def.copyWith(darkMode: true, hasSeenOnboarding: true, activeDraftSessionId: "s1"));
      final loaded = await repo.load();
      expect(loaded.darkMode, true);
      expect(loaded.hasSeenOnboarding, true);
      expect(loaded.activeDraftSessionId, "s1");

      storage.store["supplyshare_settings_v1"] = {"darkMode": "nope"};
      final recovered = await repo.load();
      expect(recovered.darkMode, false); // defaults on corrupt
    });
  });
}
