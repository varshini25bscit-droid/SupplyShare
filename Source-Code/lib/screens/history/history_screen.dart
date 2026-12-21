import "package:flutter/material.dart";
import "package:provider/provider.dart";

import "../../app_routes.dart";
import "../../core/theme/app_tokens.dart";
import "../../core/theme/app_theme.dart";
import "../../domain/models/models.dart";
import "../../shared/widgets/readiness_score_chip.dart";
import "../../shared/widgets/empty_state_view.dart";
import "../../state/assessment_state.dart";
import "../../state/checklist_state.dart";

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({super.key});

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await context.read<AssessmentState>().loadHistory();
      if (!mounted) return;
      setState(() => _ready = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AssessmentState>();
    final theme = Theme.of(context);
    if (!_ready || state.loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final history = state.history;
    final trend = history.length >= 2 ? history.first.summarySnapshot!.overallPercent - history[1].summarySnapshot!.overallPercent : null;
    return Scaffold(
      appBar: AppBar(title: const Text("Assessment History")),
      body: SafeArea(
        child: history.isEmpty
            ? const EmptyStateView(
                icon: Icons.history,
                title: "No snapshots yet",
                message: "Complete an assessment to save your first readiness snapshot.",
              )
            : ListView(keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag, 
                padding: const EdgeInsets.fromLTRB(AppTokens.space16, AppTokens.space12, AppTokens.space16, AppTokens.space24),
                children: [
                  if (trend != null)
                    Card(
                      color: trend >= 0 ? theme.colorScheme.primaryContainer : theme.colorScheme.errorContainer,
                      child: Padding(
                        padding: AppTokens.cardPadding,
                        child: Row(
                          children: [
                            Icon(trend >= 0 ? Icons.trending_up : Icons.trending_down, color: trend >= 0 ? theme.colorScheme.onPrimaryContainer : theme.colorScheme.onErrorContainer),
                            const SizedBox(width: AppTokens.space12),
                            Expanded(
                              child: Text(
                                "${trend >= 0 ? '+' : ''}$trend% since previous check",
                                style: theme.textTheme.titleMedium?.copyWith(
                                  fontWeight: FontWeight.w700,
                                  color: trend >= 0 ? theme.colorScheme.onPrimaryContainer : theme.colorScheme.onErrorContainer,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  const SizedBox(height: AppTokens.space12),
                  ...history.map((s) {
                    final snap = s.summarySnapshot!;
                    final date = s.completedAt ?? s.updatedAt;
                    return Card(
                      margin: const EdgeInsets.only(bottom: AppTokens.space8),
                      child: ListTile(
                        onTap: () => Navigator.of(context).pushNamed(
                          AppRoutes.snapshotDetail,
                          arguments: SnapshotDetailArgs(sessionId: s.id),
                        ),
                        leading: ReadinessScoreChip(percent: snap.overallPercent, band: snap.overallBand),
                        title: Text(s.title, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700), overflow: TextOverflow.ellipsis),
                        subtitle: Text("${_formatDate(date)} • ${snap.gaps.length} missing actions"),
                        trailing: const Icon(Icons.chevron_right),
                      ),
                    );
                  }),
                ],
              ),
      ),
    );
  }

  String _formatDate(DateTime dt) {
    final local = dt.toLocal();
    return "${local.year}-${local.month.toString().padLeft(2, '0')}-${local.day.toString().padLeft(2, '0')}";
  }
}

class SnapshotDetailScreen extends StatefulWidget {
  final String? sessionId;
  const SnapshotDetailScreen({super.key, this.sessionId});

  @override
  State<SnapshotDetailScreen> createState() => _SnapshotDetailScreenState();
}

class _SnapshotDetailScreenState extends State<SnapshotDetailScreen> {
  bool _ready = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final state = context.read<AssessmentState>();
      await state.loadHistory();
      final args = ModalRoute.of(context)?.settings.arguments;
      final resolvedId = widget.sessionId ?? (args is SnapshotDetailArgs ? args.sessionId : (args is String ? args : null));
      if (resolvedId == null) {
        setState(() {
          _error = "Missing snapshot id.";
          _ready = true;
        });
        return;
      }
      final found = await state.getSnapshotById(resolvedId);
      if (found == null) {
        setState(() {
          _error = "Snapshot not found.";
          _ready = true;
        });
        return;
      }
      await state.loadSnapshot(found);
      if (!mounted) return;
      setState(() => _ready = true);
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AssessmentState>();
    final theme = Theme.of(context);
    final session = state.snapshot;
    if (!_ready || state.loading) {
      return Scaffold(appBar: AppBar(title: const Text("Snapshot")), body: const Center(child: CircularProgressIndicator()));
    }
    if (_error != null || session == null || session.summarySnapshot == null) {
      return Scaffold(
        appBar: AppBar(title: const Text("Snapshot")),
        body: Center(child: Text(_error ?? "Snapshot not found.")),
      );
    }

    final snap = session.summarySnapshot!;
    final gapCount = snap.gaps.length;
    return Scaffold(
      appBar: AppBar(
        title: Text(session.title),
        actions: [
          IconButton(
            tooltip: "Delete snapshot",
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _delete(context, session.id),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag, 
          padding: const EdgeInsets.fromLTRB(AppTokens.space16, AppTokens.space12, AppTokens.space16, AppTokens.space96),
          children: [
            Row(
              children: [
                ReadinessScoreChip(percent: snap.overallPercent, band: snap.overallBand),
                const SizedBox(width: AppTokens.space12),
                Text(state.scorer.bandLabel(snap.overallBand), style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
              ],
            ),
            const SizedBox(height: AppTokens.space8),
            Text("Completed ${_formatDate(session.completedAt ?? session.updatedAt)}", style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            const SizedBox(height: AppTokens.space16),
            Text("Pillar scores", style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: AppTokens.space8),
            ..._sortedPillars(snap).map((e) {
              final title = state.pillars.firstWhere((p) => p.id == e.key, orElse: () => state.pillars.first).title;
              return Padding(
                padding: const EdgeInsets.only(bottom: AppTokens.space8),
                child: Row(
                  children: [
                    Expanded(flex: 3, child: Text(title, overflow: TextOverflow.ellipsis)),
                    Expanded(flex: 4, child: LinearProgressIndicator(value: e.value / 100, minHeight: 8)),
                    SizedBox(width: 40, child: Text("${e.value}%", textAlign: TextAlign.end, style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700))),
                  ],
                ),
              );
            }),
            const SizedBox(height: AppTokens.space16),
            Text("Recorded notes", style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: AppTokens.space8),
            if (session.responses.where((r) => r.note.trim().isNotEmpty).isEmpty)
              Text("No notes were recorded for this assessment.", style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant))
            else
              ...session.responses.where((r) => r.note.trim().isNotEmpty).map((r) {
                final qTitle = state.questions.firstWhere((q) => q.id == r.questionId, orElse: () => state.questions.first).prompt;
                return Card(
                  margin: const EdgeInsets.only(bottom: AppTokens.space8),
                  child: Padding(
                    padding: AppTokens.cardPadding,
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(qTitle, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                      const SizedBox(height: AppTokens.space4),
                      Text(r.note, style: theme.textTheme.bodyMedium),
                    ]),
                  ),
                );
              }),
            const SizedBox(height: AppTokens.space16),
            Text("Missing actions ($gapCount)", style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: AppTokens.space8),
            if (gapCount == 0)
              Text("No missing actions detected in this snapshot.", style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant))
            else
              ...snap.gaps.map((g) => Card(
                    margin: const EdgeInsets.only(bottom: AppTokens.space8),
                    child: ListTile(
                      title: Text(g.title, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
                      subtitle: Text("${_severityLabel(g.severity)} • ${g.timeframe}\n${g.recommendedAction}"),
                      isThreeLine: true,
                    ),
                  )),
            const SizedBox(height: AppTokens.space16),
            FilledButton.icon(
              onPressed: () => _importMissingActions(context, session.id),
              icon: const Icon(Icons.add_task),
              label: Text("Regenerate missing actions in checklist ($gapCount)"),
            ),
          ],
        ),
      ),
    );
  }

  List<MapEntry<String, int>> _sortedPillars(AssessmentSummarySnapshot snapshot) {
    final entries = snapshot.pillarPercents.entries.toList();
    entries.sort((a, b) => b.value.compareTo(a.value));
    return entries;
  }

  String _severityLabel(SeverityLevel level) {
    switch (level) {
      case SeverityLevel.critical:
        return "Critical";
      case SeverityLevel.high:
        return "High";
      case SeverityLevel.moderate:
        return "Moderate";
      case SeverityLevel.ready:
        return "Low";
    }
  }

  String _formatDate(DateTime dt) {
    final local = dt.toLocal();
    return "${local.year}-${local.month.toString().padLeft(2, '0')}-${local.day.toString().padLeft(2, '0')}";
  }

  Future<void> _importMissingActions(BuildContext context, String sessionId) async {
    final count = await context.read<AssessmentState>().saveSessionGapsToChecklist(sessionId);
    if (!context.mounted) return;
    await context.read<ChecklistState>().load();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Regenerated $count action(s) in your checklist.")));
  }

  Future<void> _delete(BuildContext context, String sessionId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete snapshot?"),
        content: const Text("This removes the saved snapshot. Checklist items already created will remain."),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text("Cancel")),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text("Delete"),
          ),
        ],
      ),
    );
    if (confirm != true || !context.mounted) return;
    await context.read<AssessmentState>().deleteSnapshot(sessionId);
    if (!context.mounted) return;
    Navigator.of(context).pop();
  }
}

