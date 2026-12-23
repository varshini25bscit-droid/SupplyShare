import "package:flutter/material.dart";
import "package:flutter/services.dart";
import "package:provider/provider.dart";

import "../../core/constants/app_constants.dart";
import "../../data/services/storage_service.dart";
import "../../core/theme/app_tokens.dart";
import "../../domain/models/models.dart";
import "../../shared/widgets/section_card.dart";
import "../../shared/widgets/status_banner.dart";
import "../../state/app_state.dart";
import "../../state/assessment_state.dart";
import "../../state/checklist_state.dart";

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool _busy = false;

  @override
  Widget build(BuildContext context) {
    final appState = context.watch<AppState>();
    final assessmentState = context.watch<AssessmentState>();
    final checklistState = context.watch<ChecklistState>();
    final theme = Theme.of(context);

    return SafeArea(
      child: ListView(keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag, 
        padding: AppTokens.pagePadding,
        children: [
          Text("Settings", style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: AppTokens.space8),
          Text("Offline-first controls and data safety.", style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
          const SizedBox(height: AppTokens.space16),
          const StatusBanner(
            title: "Offline only",
            message: "All assessments, notes, and checklist items stay on this device. SupplyShare does not upload or sync your data.",
            tone: StatusBannerTone.info,
          ),
          const SizedBox(height: AppTokens.space16),
          SectionCard(
            title: "Appearance",
            subtitle: "Choose light, dark, or system theme.",
            child: SegmentedButton<ThemePref>(
              segments: const [
                ButtonSegment(value: ThemePref.system, label: Text("System"), icon: Icon(Icons.brightness_auto)),
                ButtonSegment(value: ThemePref.light, label: Text("Light"), icon: Icon(Icons.light_mode)),
                ButtonSegment(value: ThemePref.dark, label: Text("Dark"), icon: Icon(Icons.dark_mode)),
              ],
              selected: {appState.themePref},
              onSelectionChanged: (s) => appState.setThemePref(s.first),
            ),
          ),
          const SizedBox(height: AppTokens.space16),
          SectionCard(
            title: "Export follow-up checklist",
            subtitle: "Copy clean text for offline printing, messaging, or sharing.",
            child: Wrap(
              spacing: AppTokens.space8,
              runSpacing: AppTokens.space8,
              children: [
                OutlinedButton.icon(
                  onPressed: () => _copy("Checklist (Text)", _checklistText(checklistState.items, markdown: false)),
                  icon: const Icon(Icons.copy_all_outlined),
                  label: const Text("Copy text"),
                ),
                OutlinedButton.icon(
                  onPressed: () => _copy("Checklist (Markdown)", _checklistText(checklistState.items, markdown: true)),
                  icon: const Icon(Icons.code_outlined),
                  label: const Text("Copy Markdown"),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppTokens.space16),
          SectionCard(
            title: "Export assessment summary",
            subtitle: "Copy the latest completed snapshot report.",
            child: Wrap(
              spacing: AppTokens.space8,
              runSpacing: AppTokens.space8,
              children: [
                OutlinedButton.icon(
                  onPressed: () => _copy("Assessment summary (Text)", _summaryText(assessmentState, markdown: false)),
                  icon: const Icon(Icons.description_outlined),
                  label: const Text("Copy text"),
                ),
                OutlinedButton.icon(
                  onPressed: () => _copy("Assessment summary (Markdown)", _summaryText(assessmentState, markdown: true)),
                  icon: const Icon(Icons.code_outlined),
                  label: const Text("Copy Markdown"),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppTokens.space16),
          SectionCard(
            title: "Data safety",
            subtitle: "Permanently remove all local assessments, notes, checklist items, and preferences.",
            child: OutlinedButton.icon(
              style: OutlinedButton.styleFrom(foregroundColor: theme.colorScheme.error, side: BorderSide(color: theme.colorScheme.error)),
              onPressed: _busy ? null : () => _resetAll(context),
              icon: const Icon(Icons.delete_forever_outlined),
              label: const Text("Reset All Local Data"),
            ),
          ),
          const SizedBox(height: AppTokens.space16),
          const SectionCard(
            title: "About",
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("SupplyShare v1.0.0 (1)"),
                SizedBox(height: AppTokens.space8),
                Text(AppConstants.disclaimer),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _copy(String label, String text) async {
    await Clipboard.setData(ClipboardData(text: text));
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("$label copied to clipboard.")));
  }

  String _checklistText(List<ChecklistItem> items, {required bool markdown}) {
    if (items.isEmpty) return markdown ? "# Follow-Up Checklist\n\nNo items yet." : "Follow-Up Checklist\n\nNo items yet.";
    final buffer = StringBuffer();
    if (markdown) {
      buffer.writeln("# Follow-Up Checklist");
      buffer.writeln();
      for (final item in items) {
        final mark = item.isCompleted ? "x" : " ";
        buffer.writeln("- [$mark] ${item.title} — ${_priorityLabel(item.priority)} — ${item.category} — ${item.timeframe}");
        if (item.notes.trim().isNotEmpty) buffer.writeln("  - ${item.notes.trim()}");
        if (item.completedAt != null) buffer.writeln("  - Completed: ${item.completedAt!.toLocal().toIso8601String()}");
      }
    } else {
      buffer.writeln("FOLLOW-UP CHECKLIST");
      buffer.writeln("====================");
      for (final item in items) {
        buffer.writeln("${item.isCompleted ? '[x]' : '[ ]'} ${item.title}");
        buffer.writeln("    ${_priorityLabel(item.priority)} | ${item.category} | ${item.timeframe}");
        if (item.notes.trim().isNotEmpty) buffer.writeln("    Note: ${item.notes.trim()}");
        if (item.completedAt != null) buffer.writeln("    Completed: ${item.completedAt!.toLocal().toIso8601String()}");
        buffer.writeln();
      }
    }
    return buffer.toString().trim();
  }

  String _summaryText(AssessmentState state, {required bool markdown}) {
    final session = state.history.isNotEmpty ? state.history.first : state.session;
    final snapshot = session?.summarySnapshot;
    if (snapshot == null) return markdown ? "# Assessment Summary\n\nNo completed assessment yet." : "ASSESSMENT SUMMARY\n\nNo completed assessment yet.";

    final buffer = StringBuffer();
    if (markdown) {
      buffer.writeln("# Assessment Summary — ${session!.title}");
      buffer.writeln();
      buffer.writeln("**Readiness:** ${snapshot.overallPercent}% (${state.scorer.bandLabel(snapshot.overallBand)})");
      buffer.writeln();
      buffer.writeln("## Pillar Scores");
      for (final entry in snapshot.pillarPercents.entries) {
        final title = state.pillars.firstWhere((p) => p.id == entry.key, orElse: () => state.pillars.first).title;
        buffer.writeln("- $title: ${entry.value}%");
      }
      buffer.writeln();
      buffer.writeln("## Missing Actions");
      if (snapshot.gaps.isEmpty) {
        buffer.writeln("None detected.");
      } else {
        for (final gap in snapshot.gaps) {
          buffer.writeln("- [${_severityLabel(gap.severity)}] ${gap.title} — ${gap.timeframe}");
          buffer.writeln("  - ${gap.recommendedAction}");
        }
      }
      buffer.writeln();
      buffer.writeln("> ${AppConstants.disclaimer}");
    } else {
      buffer.writeln("ASSESSMENT SUMMARY — ${session!.title}");
      buffer.writeln("=======================================");
      buffer.writeln("Readiness: ${snapshot.overallPercent}% (${state.scorer.bandLabel(snapshot.overallBand)})");
      buffer.writeln();
      buffer.writeln("PILLAR SCORES");
      for (final entry in snapshot.pillarPercents.entries) {
        final title = state.pillars.firstWhere((p) => p.id == entry.key, orElse: () => state.pillars.first).title;
        buffer.writeln("- $title: ${entry.value}%");
      }
      buffer.writeln();
      buffer.writeln("MISSING ACTIONS");
      if (snapshot.gaps.isEmpty) {
        buffer.writeln("None detected.");
      } else {
        for (final gap in snapshot.gaps) {
          buffer.writeln("- [${_severityLabel(gap.severity)}] ${gap.title} (${gap.timeframe})");
          buffer.writeln("  ${gap.recommendedAction}");
        }
      }
      buffer.writeln();
      buffer.writeln("Disclaimer: ${AppConstants.disclaimer}");
    }
    return buffer.toString().trim();
  }

  String _priorityLabel(ChecklistPriority p) {
    switch (p) {
      case ChecklistPriority.critical:
        return "Critical";
      case ChecklistPriority.high:
        return "High";
      case ChecklistPriority.medium:
        return "Medium";
      case ChecklistPriority.low:
        return "Low";
    }
  }

  String _severityLabel(SeverityLevel s) {
    switch (s) {
      case SeverityLevel.critical:
        return "Critical";
      case SeverityLevel.high:
        return "High";
      case SeverityLevel.moderate:
        return "Medium";
      case SeverityLevel.ready:
        return "Low";
    }
  }

  Future<void> _resetAll(BuildContext context) async {
    final first = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Reset all local data?"),
        content: const Text("This removes all assessments, notes, checklist items, and preferences stored on this device. This cannot be undone."),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text("Cancel")),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text("Continue"),
          ),
        ],
      ),
    );
    if (first != true || !context.mounted) return;

    final confirmController = TextEditingController();
    final second = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Final confirmation"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text("Type RESET to permanently erase local SupplyShare data."),
            const SizedBox(height: AppTokens.space8),
            TextField(
              controller: confirmController,
              autofocus: true,
              decoration: const InputDecoration(hintText: "RESET", border: OutlineInputBorder()),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text("Cancel")),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error),
            onPressed: () => Navigator.of(context).pop(confirmController.text.trim() == "RESET"),
            child: const Text("Erase now"),
          ),
        ],
      ),
    );
    confirmController.dispose();
    if (second != true || !context.mounted) return;

    setState(() => _busy = true);
    await StorageService().clearAll();
    await context.read<AppState>().resetAll();
    await context.read<AssessmentState>().resetAfterDataClear();
    await context.read<ChecklistState>().resetAfterDataClear();
    if (!context.mounted) return;
    setState(() => _busy = false);
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text("All local data has been reset.")));
  }
}

