import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:supplyshare/data/storage/local_storage.dart';
import 'package:supplyshare/models/assessment_record.dart';

void main() {
  group('InMemoryLocalStorage', () {
    test('writes, reads, deletes, and clears JSON payloads', () async {
      final storage = InMemoryLocalStorage();
      await storage.writeJson('k1', {'count': 3, 'ok': true});
      expect(await storage.readJson('k1'), {'count': 3, 'ok': true});

      await storage.delete('k1');
      expect(await storage.readJson('k1'), isNull);

      await storage.writeJson('a', {'v': 1});
      await storage.writeJson('b', {'v': 2});
      await storage.clearAll();
      expect(await storage.readJson('a'), isNull);
      expect(await storage.readJson('b'), isNull);
    });
  });

  group('FileLocalStorage', () {
    late Directory tempDir;
    late FileLocalStorage storage;

    setUp(() async {
      tempDir = await Directory.systemTemp.createTemp('supplyshare_test_');
      storage = FileLocalStorage(directory: tempDir);
    });

    tearDown(() async {
      if (await tempDir.exists()) {
        await tempDir.delete(recursive: true);
      }
    });

    test('persists JSON across reads and handles corrupt data gracefully', () async {
      await storage.writeJson('supplies', {'items': ['water', 'food']});
      final loaded = await storage.readJson('supplies');
      expect(loaded, {'items': ['water', 'food']});

      // Simulate corrupt JSON file
      final corruptFile = File('${tempDir.path}${Platform.pathSeparator}corrupt.json');
      await corruptFile.writeAsString('{invalid json');
      expect(await storage.readJson('corrupt'), isNull);

      await storage.clearAll();
      expect(await storage.readJson('supplies'), isNull);
    });
  });

  group('AssessmentRecord', () {
    test('round-trips to and from JSON', () {
      final now = DateTime.utc(2026, 12, 28, 10, 30);
      final record = AssessmentRecord(
        id: 'asm-1',
        timestamp: now,
        scorePercent: 80,
        answers: const [true, true, true, true, false],
        categoryScores: const {'Water': 100, 'Sharing': 0},
      );

      final restored = AssessmentRecord.fromJson(record.toJson());
      expect(restored.id, 'asm-1');
      expect(restored.timestamp, now);
      expect(restored.scorePercent, 80);
      expect(restored.answers, [true, true, true, true, false]);
      expect(restored.categoryScores, {'Water': 100, 'Sharing': 0});
    });
  });
}
