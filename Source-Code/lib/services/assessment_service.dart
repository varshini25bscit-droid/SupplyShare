import '../data/storage/local_storage.dart';
import '../models/assessment_record.dart';

/// Application service managing preparedness assessment history and scoring.
class AssessmentService {
  AssessmentService({
    LocalStorage? storage,
    this.storageKey = 'assessments_v1',
  }) : _storage = storage ?? InMemoryLocalStorage();

  final LocalStorage _storage;
  final String storageKey;
  final List<AssessmentRecord> _history = <AssessmentRecord>[];

  static const List<String> defaultCategories = <String>[
    'Water',
    'Health',
    'Safety',
    'Food',
    'Sharing',
  ];

  List<AssessmentRecord> get history =>
      List<AssessmentRecord>.unmodifiable(_history);

  AssessmentRecord? get latest => _history.isEmpty ? null : _history.first;

  int? get scoreDeltaFromPrevious {
    if (_history.length < 2) return null;
    return _history[0].scorePercent - _history[1].scorePercent;
  }

  Future<void> load() async {
    final data = await _storage.readJson(storageKey);
    if (data == null) return;
    final rawList = data['records'];
    if (rawList is! List) return;
    _history
      ..clear()
      ..addAll(
        rawList
            .whereType<Map<String, dynamic>>()
            .map(AssessmentRecord.fromJson)
            .where((r) => r.id.isNotEmpty),
      );
  }

  Future<AssessmentRecord> recordAssessment({
    required List<bool> answers,
    List<String> categories = defaultCategories,
    DateTime? timestamp,
  }) async {
    final total = answers.isEmpty ? 1 : answers.length;
    final checked = answers.where((a) => a).length;
    final scorePercent = ((checked / total) * 100).round();

    final categoryScores = <String, int>{};
    for (var i = 0; i < answers.length && i < categories.length; i++) {
      categoryScores[categories[i]] = answers[i] ? 100 : 0;
    }

    final when = timestamp ?? DateTime.now();
    final record = AssessmentRecord(
      id: 'asm-${when.microsecondsSinceEpoch}',
      timestamp: when,
      scorePercent: scorePercent,
      answers: List<bool>.unmodifiable(answers),
      categoryScores: Map<String, int>.unmodifiable(categoryScores),
    );

    _history.insert(0, record);
    await _storage.writeJson(storageKey, <String, dynamic>{
      'records': _history.map((r) => r.toJson()).toList(growable: false),
    });
    return record;
  }

  Future<void> clearHistory() async {
    _history.clear();
    await _storage.delete(storageKey);
  }
}
