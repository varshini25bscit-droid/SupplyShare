import "package:flutter/material.dart";
import "package:provider/provider.dart";

import "../../app_routes.dart";
import "../../core/constants/app_constants.dart";
import "../../core/theme/app_tokens.dart";
import "../../domain/models/models.dart";
import "../../shared/widgets/priority_badge.dart";
import "../../shared/widgets/readiness_score_chip.dart";
import "../../state/assessment_state.dart";
import "../../state/checklist_state.dart";

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final assessmentState = context.watch<AssessmentState>();
    final checklistState = context.watch<ChecklistState>();

    final session = assessmentState.session;
    final hasDraft = session != null &&
        session.status != AssessmentStatus.completed &&
        session.responses.isNotEmpty;
    final latestSnapshot = session?.summarySnapshot;
    final completedHistory = assessmentState.history;
    final activeSnapshot = latestSnapshot ??
        (completedHistory.isNotEmpty ? completedHistory.first.summarySnapshot : null);

    final openItems = checklistState.items.where((i) => !i.isCompleted).toList();
    final doneCount = checklistState.items.length - openItems.length;
    final totalChecklist = checklistState.items.length;
    final checklistProgress = totalChecklist == 0 ? 0.0 : doneCount / totalChecklist;
    final topActions = openItems.take(3).toList();

    return SafeArea(
      child: ListView(
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        padding: AppTokens.pagePadding,
        children: [
          Text(
            AppConstants.appName,
            style: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: AppTokens.space4),
          Text(
            AppConstants.appTagline,
            style: theme.textTheme.bodyLarge?.copyWith(color: scheme.onSurfaceVariant),
          ),
          const SizedBox(height: AppTokens.space16),
          if (hasDraft) ...[
            Card(
              color: scheme.secondaryContainer,
              child: Padding(
                padding: AppTokens.cardPadding,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.edit_note, color: scheme.onSecondaryContainer),
                        const SizedBox(width: AppTokens.space8),
                        Expanded(
                          child: Text(
                            "Draft in progress",
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: scheme.onSecondaryContainer,
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppTokens.space8),
                    Text(
                      "${session.responses.length} of ${assessmentState.totalCount} questions answered.",
                      style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSecondaryContainer),
                    ),
                    const SizedBox(height: AppTokens.space12),
                    FilledButton.tonalIcon(
                      onPressed: () => Navigator.of(context).pushNamed(AppRoutes.assessmentWizard),
                      icon: const Icon(Icons.play_arrow_outlined),
                      label: const Text("Resume draft"),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppTokens.space16),
          ],
          Card(
            child: Padding(
              padding: AppTokens.cardPadding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          "Readiness overview",
                          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                      if (activeSnapshot != null)
                        ReadinessScoreChip(
                          percent: activeSnapshot.overallPercent,
                          band: activeSnapshot.overallBand,
                        ),
                    ],
                  ),
                  const SizedBox(height: AppTokens.space8),
                  if (activeSnapshot == null)
                    Text(
                      "Start an assessment to see your readiness score, gaps, and next actions.",
                      style: theme.textTheme.bodyMedium,
                    )
                  else ...[
                    Text(
                      "${assessmentState.scorer.bandLabel(activeSnapshot.overallBand)} — ${activeSnapshot.gaps.length} gap(s) identified in your latest check.",
                      style: theme.textTheme.bodyMedium,
                    ),
                    const SizedBox(height: AppTokens.space8),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppTokens.radiusSm),
                      child: LinearProgressIndicator(
                        value: activeSnapshot.overallPercent / 100,
                        minHeight: 8,
                      ),
                    ),
                  ],
                  const SizedBox(height: AppTokens.space16),
                  FilledButton.icon(
                    onPressed: () => Navigator.of(context).pushNamed(AppRoutes.assessmentWizard),
                    icon: const Icon(Icons.assignment_outlined),
                    label: const Text("Start assessment"),
                  ),
                  if (activeSnapshot != null) ...[
                    const SizedBox(height: AppTokens.space8),
                    OutlinedButton.icon(
                      onPressed: () => Navigator.of(context).pushNamed(AppRoutes.resultsReport),
                      icon: const Icon(Icons.analytics_outlined),
                      label: const Text("View latest gap report"),
                    ),
                  ],
                ],
              ),
            ),
          ),
          const SizedBox(height: AppTokens.space16),
          Card(
            child: Padding(
              padding: AppTokens.cardPadding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          "Follow-up checklist",
                          style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                        ),
                      ),
                      Text(
                        "$doneCount/$totalChecklist done",
                        style: theme.textTheme.labelLarge?.copyWith(color: scheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppTokens.space8),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(AppTokens.radiusSm),
                    child: LinearProgressIndicator(value: checklistProgress, minHeight: 8),
                  ),
                  const SizedBox(height: AppTokens.space12),
                  if (topActions.isEmpty)
                    Text(
                      totalChecklist == 0
                          ? "Save missing actions after an assessment to build a prioritized follow-up plan."
                          : "All saved follow-up actions are complete.",
                      style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                    )
                  else
                    for (final item in topActions)
                      Padding(
                        padding: const EdgeInsets.only(bottom: AppTokens.space8),
                        child: Row(
                          children: [
                            PriorityBadge(level: _severityFor(item.priority)),
                            const SizedBox(width: AppTokens.space8),
                            Expanded(
                              child: Text(
                                item.title,
                                maxLines: 2,
                                overflow: TextOverflow.ellipsis,
                                style: theme.textTheme.bodyMedium,
                              ),
                            ),
                          ],
                        ),
                      ),
                ],
              ),
            ),
          ),
          const SizedBox(height: AppTokens.space16),
          Text(
            AppConstants.disclaimer,
            style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  SeverityLevel _severityFor(ChecklistPriority priority) {
    switch (priority) {
      case ChecklistPriority.critical:
        return SeverityLevel.critical;
      case ChecklistPriority.high:
        return SeverityLevel.high;
      case ChecklistPriority.medium:
        return SeverityLevel.moderate;
      case ChecklistPriority.low:
        return SeverityLevel.ready;
    }
  }
}

