import "dart:async";

import "package:flutter/material.dart";
import "package:uuid/uuid.dart";

import "../data/repositories/repository_interfaces.dart";
import "../data/seed/seed_data.dart";
import "../domain/models/models.dart";
import "../domain/services/services.dart";

class AssessmentState extends ChangeNotifier {
  final AssessmentRepository assessmentRepo;
  final ChecklistRepository checklistRepo;
  final SettingsRepository settingsRepo;

  final ReadinessScorer scorer;
  final GapDetector gapDetector;
  final ChecklistGenerator checklistGenerator;

  AssessmentSession? _session;
  List<AssessmentSession> _history = [];
  AssessmentSession? _snapshot;
  bool _loading = false;
  bool _saving = false;
  String? _error;

  static const _uuid = Uuid();

  AssessmentState({
    required this.assessmentRepo,
    required this.checklistRepo,
    required this.settingsRepo,
    ReadinessScorer? scorer,
    GapDetector? gapDetector,
    ChecklistGenerator? checklistGenerator,
  })  : scorer = scorer ?? const ReadinessScorer(),
        gapDetector = gapDetector ?? const GapDetector(),
        checklistGenerator = checklistGenerator ?? const ChecklistGenerator();

  AssessmentSession? get session => _session;
  List<AssessmentSession> get history => List.unmodifiable(_history);
  AssessmentSession? get snapshot => _snapshot;
  bool get loading => _loading;
  bool get saving => _saving;
  String? get error => _error;
  List<AssessmentPillar> get pillars => SeedData.pillars;
  List<AssessmentQuestion> get questions => SeedData.questions;

  QuestionResponse? responseFor(String questionId) {
    final s = _session;
    if (s == null) return null;
    for (final r in s.responses) {
      if (r.questionId == questionId) return r;
    }
    return null;
  }

  int get answeredCount => _session?.responses.length ?? 0;
  int get totalCount => questions.length;

  Future<void> loadDraft({String? sessionId}) async {
    _loading = true;
    _error = null;
    notifyListeners();
    try {
      AssessmentSession? found;
      if (sessionId != null) {
        found = await assessmentRepo.getById(sessionId);
      } else {
        final settings = await settingsRepo.load();
        if (settings.activeDraftSessionId != null) {
          found = await assessmentRepo.getById(settings.activeDraftSessionId!);
        }
        found ??= await assessmentRepo.getActiveDraft();
      }
      _session = found ?? _newDraft();
      await _persist();
    } catch (e) {
      _error = "Could not load draft.";
      _session ??= _newDraft();
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  AssessmentSession _newDraft() {
    final now = DateTime.now();
    return AssessmentSession(
      id: _uuid.v4(),
      title: "Supply Readiness Assessment",
      createdAt: now,
      updatedAt: now,
      completedAt: null,
      status: AssessmentStatus.inProgress,
      responses: const [],
      summarySnapshot: null,
    );
  }

  Future<void> setTitle(String title) async {
    final s = _session;
    if (s == null) return;
    _session = s.copyWith(title: title.trim().isEmpty ? "Untitled assessment" : title.trim(), updatedAt: DateTime.now());
    notifyListeners();
    await _persist();
  }

  Future<void> setAnswer(String questionId, AnswerValue value, {String? note}) async {
    final s = _session;
    if (s == null) return;
    final now = DateTime.now();
    final list = List<QuestionResponse>.from(s.responses);
    final idx = list.indexWhere((r) => r.questionId == questionId);
    final existing = idx >= 0 ? list[idx] : null;
    final updated = QuestionResponse(
      questionId: questionId,
      value: value,
      note: note ?? existing?.note ?? "",
      updatedAt: now,
    );
    if (idx >= 0) {
      list[idx] = updated;
    } else {
      list.add(updated);
    }
    _session = s.copyWith(responses: list, updatedAt: now, status: AssessmentStatus.inProgress);
    notifyListeners();
    await _persist();
  }

  Future<void> setNote(String questionId, String note) async {
    final s = _session;
    if (s == null) return;
    final idx = s.responses.indexWhere((r) => r.questionId == questionId);
    if (idx < 0) return; // only save note when an answer exists
    final list = List<QuestionResponse>.from(s.responses);
    list[idx] = list[idx].copyWith(note: note, updatedAt: DateTime.now());
    _session = s.copyWith(responses: list, updatedAt: DateTime.now());
    notifyListeners();
    await _persist();
  }

  Future<void> discardDraft() async {
    final s = _session;
    if (s != null) {
      await assessmentRepo.delete(s.id);
    }
    final settings = await settingsRepo.load();
    await settingsRepo.save(settings.copyWith(clearActiveDraft: true));
    _session = _newDraft();
    await _persist();
    notifyListeners();
  }

  Future<AssessmentSummarySnapshot> completeAssessment() async {
    final s = _session;
    if (s == null) throw StateError("No session");
    final result = scorer.calculate(pillars: pillars, questions: questions, responses: s.responses);
    final gaps = gapDetector.detect(pillars: pillars, questions: questions, responses: s.responses);
    final now = DateTime.now();
    final snapshot = AssessmentSummarySnapshot(
      overallPercent: result.overallPercent,
      overallBand: result.overallBand,
      pillarPercents: result.pillarPercents,
      gaps: gaps,
      generatedAt: now,
    );
    _session = s.copyWith(
      status: AssessmentStatus.completed,
      completedAt: now,
      updatedAt: now,
      summarySnapshot: snapshot,
    );
    await _persist();
    final settings = await settingsRepo.load();
    await settingsRepo.save(settings.copyWith(clearActiveDraft: true));
    notifyListeners();
    return snapshot;
  }

  Future<int> saveGapsToChecklist({Set<String>? selectedQuestionIds}) async {
    final s = _session;
    if (s == null) return 0;
    return _saveGapsForSession(s, selectedQuestionIds: selectedQuestionIds);
  }

  Future<void> resetAfterDataClear() async {
    _session = _newDraft();
    _history = const [];
    _snapshot = null;
    _error = null;
    await _persist();
    notifyListeners();
  }

  Future<void> loadHistory() async {
    _loading = true;
    notifyListeners();
    try {
      final all = await assessmentRepo.loadAll();
      _history = all
          .where((s) => s.status == AssessmentStatus.completed && s.summarySnapshot != null)
          .toList()
        ..sort((a, b) => (b.completedAt ?? b.updatedAt).compareTo(a.completedAt ?? a.updatedAt));
    } finally {
      _loading = false;
      notifyListeners();
    }
  }

  Future<AssessmentSession?> getSnapshotById(String id) => assessmentRepo.getById(id);

  Future<void> loadSnapshot(AssessmentSession session) async {
    _snapshot = session;
    notifyListeners();
  }

  Future<int> saveSessionGapsToChecklist(String sessionId) async {
    final session = await assessmentRepo.getById(sessionId);
    if (session == null || session.summarySnapshot == null) return 0;
    final count = await _saveGapsForSession(session);
    await loadHistory();
    return count;
  }

  Future<void> deleteSnapshot(String sessionId) async {
    await assessmentRepo.delete(sessionId);
    if (_snapshot?.id == sessionId) _snapshot = null;
    if (_session?.id == sessionId) {
      _session = _newDraft();
      await _persist();
    }
    await loadHistory();
    notifyListeners();
  }

  Future<int> _saveGapsForSession(AssessmentSession s, {Set<String>? selectedQuestionIds}) async {
    final snap = s.summarySnapshot;
    if (snap == null) return 0;
    final existing = await checklistRepo.loadAll();
    final items = checklistGenerator.generate(
      sessionId: s.id,
      gaps: snap.gaps,
      pillars: pillars,
      now: DateTime.now(),
      existing: existing,
      selectedQuestionIds: selectedQuestionIds,
    );
    for (final item in items) {
      await checklistRepo.upsert(item);
    }
    return items.length;
  }

  Future<void> _persist() async {
    final s = _session;
    if (s == null) return;
    _saving = true;
    notifyListeners();
    try {
      await assessmentRepo.upsert(s);
      final settings = await settingsRepo.load();
      if (s.status != AssessmentStatus.completed) {
        await settingsRepo.save(settings.copyWith(activeDraftSessionId: s.id));
      }
    } finally {
      _saving = false;
      notifyListeners();
    }
  }
}
