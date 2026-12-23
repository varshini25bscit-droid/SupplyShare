 import "package:flutter/material.dart";
import "package:provider/provider.dart";

import "../../app_routes.dart";
import "../../core/theme/app_tokens.dart";
import "../../core/theme/app_theme.dart";
import "../../domain/models/models.dart";
import "../../shared/widgets/priority_badge.dart";
import "../../shared/widgets/readiness_score_chip.dart";
import "../../shared/widgets/section_card.dart";
import "../../state/assessment_state.dart";
import "../../state/checklist_state.dart";

class ResultsReportScreen extends StatefulWidget {
  const ResultsReportScreen({super.key});

  @override
  State<ResultsReportScreen> createState() => _ResultsReportScreenState();
}

class _ResultsReportScreenState extends State<ResultsReportScreen> {
  bool _savingAll = false;
  final Set<String> _selected = {};

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final state = context.read<AssessmentState>();
      final gaps = state.session?.summarySnapshot?.gaps ?? const [];
      _selected.addAll(gaps.map((g) => g.questionId));
      if (mounted) setState(() {});
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AssessmentState>();
    final theme = Theme.of(context);
    final session = state.session;
    final snapshot = session?.summarySnapshot;
    if (snapshot == null || session == null) {
      return Scaffold(
        appBar: AppBar(title: const Text("Results")),
        body: const Center(child: Text("No completed assessment found. Complete an assessment to view results.")),
      );
    }

    final bandLabel = state.scorer.bandLabel(snapshot.overallBand);
    final weak = snapshot.pillarPercents.entries.toList()..sort((a, b) => a.value.compareTo(b.value));
    final weakest = weak.isEmpty ? null : weak.first;
    final gaps = snapshot.gaps;

    return Scaffold(
      appBar: AppBar(
        title: Text("Results — ${session.title}"),
        actions: [
          IconButton(
            tooltip: "Settings",
            onPressed: () => Navigator.of(context).pushNamed(AppRoutes.settings),
            icon: const Icon(Icons.settings_outlined),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag, 
          padding: AppTokens.pagePadding,
          children: [
            Row(
              children: [
                ReadinessScoreChip(percent: snapshot.overallPercent, band: snapshot.overallBand),
                const SizedBox(width: AppTokens.space12),
                Text(bandLabel, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
              ],
            ),
            const SizedBox(height: AppTokens.space12),
            Text(
              weakest == null
                  ? "No pillar data available."
                  : "Strongest next step: focus on ${_pillarTitle(state, weakest.key)} (${weakest.value}%). ${_actionSummary(gaps)}",
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: AppTokens.space16),
            SectionCard(
              title: "Pillar breakdown",
              subtitle: "Horizontal bars highlight your weakest areas first.",
              child: Column(
                children: weak.map((e) {
                  final pct = e.value;
                  final tone = state.scorer.bandFor(pct);
                  return Padding(
                    padding: const EdgeInsets.only(bottom: AppTokens.space12),
                    child: Row(
                      children: [
                        Expanded(
                          flex: 3,
                          child: Text(_pillarTitle(state, e.key), style: theme.textTheme.bodyMedium, overflow: TextOverflow.ellipsis),
                        ),
                        Expanded(
                          flex: 4,
                          child: ClipRRect(
                            borderRadius: BorderRadius.circular(AppTokens.radiusSm),
                            child: LinearProgressIndicator(
                              value: pct / 100,
                              minHeight: 10,
                              color: _barColor(context, tone),
                            ),
                          ),
                        ),
                        SizedBox(width: 40, child: Text("$pct%", textAlign: TextAlign.end, style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700))),
                      ],
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: AppTokens.space16),
            SectionCard(
              title: "Missing actions",
              subtitle: "Prioritized by risk and pillar importance.",
              trailing: Text("${gaps.length} items", style: theme.textTheme.labelMedium),
              child: gaps.isEmpty
                  ? const Text("No missing actions detected. Keep maintaining your supplies.")
                  : Column(
                      children: [
                        for (final tier in SeverityLevel.values)
                          _gapTierSection(context, tier, gaps.where((g) => g.severity == tier).toList(), state, theme),
                      ],
                    ),
            ),
            const SizedBox(height: AppTokens.space16),
            FilledButton.icon(
              onPressed: _savingAll || _selected.isEmpty ? null : () => _saveSelected(context),
              icon: _savingAll
                  ? const SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2))
                  : const Icon(Icons.add_task),
              label: Text(_savingAll ? "Saving..." : "Save All Missing Actions to Checklist (${_selected.length})"),
            ),
            const SizedBox(height: AppTokens.space24),
            Text(
              "Preparedness disclaimer: SupplyShare provides general guidance only and is not medical, legal, or emergency-response advice. In an emergency, contact local authorities and emergency services.",
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Widget _gapTierSection(BuildContext context, SeverityLevel tier, List<MissingActionGap> gaps, AssessmentState state, ThemeData theme) {
    if (gaps.isEmpty) return const SizedBox.shrink();
    final label = state.scorer.bandLabel(tier);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: AppTokens.space8, bottom: AppTokens.space8),
          child: Row(children: [PriorityBadge(level: tier), const SizedBox(width: AppTokens.space8), Text(label, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700))]),
        ),
        ...gaps.map((g) => _GapTile(
              gap: g,
              selected: _selected.contains(g.questionId),
              onToggle: (v) => setState(() {
                if (v) {
                  _selected.add(g.questionId);
                } else {
                  _selected.remove(g.questionId);
                }
              }),
            )),
      ],
    );
  }

  String _actionSummary(List<MissingActionGap> gaps) {
    if (gaps.isEmpty) return "No urgent gaps detected.";
    final critical = gaps.where((g) => g.severity == SeverityLevel.critical).length;
    if (critical > 0) return "$critical critical action(s) need attention now.";
    return "${gaps.length} improvement action(s) are ready for your checklist.";
  }

  String _pillarTitle(AssessmentState state, String id) {
    for (final p in state.pillars) {
      if (p.id == id) return p.title;
    }
    return id;
  }

  Color _barColor(BuildContext context, SeverityLevel band) {
    final c = context.readiness;
    switch (band) {
      case SeverityLevel.critical:
        return c.critical;
      case SeverityLevel.high:
        return c.high;
      case SeverityLevel.moderate:
        return c.moderate;
      case SeverityLevel.ready:
        return c.ready;
    }
  }

  Future<void> _saveSelected(BuildContext context) async {
    setState(() => _savingAll = true);
    final count = await context.read<AssessmentState>().saveGapsToChecklist(selectedQuestionIds: Set.of(_selected));
    if (!mounted) return;
    await context.read<ChecklistState>().load();
    if (!mounted) return;
    setState(() => _savingAll = false);
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Saved $count action(s) to your checklist.")));
  }
}

class _GapTile extends StatelessWidget {
  final MissingActionGap gap;
  final bool selected;
  final ValueChanged<bool> onToggle;
  const _GapTile({required this.gap, required this.selected, required this.onToggle});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      margin: const EdgeInsets.only(bottom: AppTokens.space8),
      child: ExpansionTile(
        leading: Checkbox(value: selected, onChanged: (v) => onToggle(v ?? false)),
        title: Text(gap.title, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
        subtitle: Text(gap.timeframe, style: theme.textTheme.labelMedium),
        childrenPadding: const EdgeInsets.fromLTRB(AppTokens.space16, 0, AppTokens.space16, AppTokens.space16),
        children: [
          Align(
            alignment: Alignment.centerLeft,
            child: Text("Prevention rationale", style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700)),
          ),
          const SizedBox(height: AppTokens.space4),
          Align(alignment: Alignment.centerLeft, child: Text(gap.rationale, style: theme.textTheme.bodyMedium)),
          const SizedBox(height: AppTokens.space12),
          Align(alignment: Alignment.centerLeft, child: Text("Recommended next step", style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700))),
          const SizedBox(height: AppTokens.space4),
          Align(alignment: Alignment.centerLeft, child: Text(gap.recommendedAction, style: theme.textTheme.bodyMedium)),
        ],
      ),
    );
  }
}

