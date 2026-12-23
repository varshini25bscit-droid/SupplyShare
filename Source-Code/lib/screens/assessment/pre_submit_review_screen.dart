import "package:flutter/material.dart";
import "package:provider/provider.dart";

import "../../app_routes.dart";
import "../../core/theme/app_tokens.dart";
import "../../shared/widgets/confirm_dialog.dart";
import "../../state/assessment_state.dart";

class PreSubmitReviewScreen extends StatefulWidget {
  final String? sessionId;
  const PreSubmitReviewScreen({super.key, this.sessionId});

  @override
  State<PreSubmitReviewScreen> createState() => _PreSubmitReviewScreenState();
}

class _PreSubmitReviewScreenState extends State<PreSubmitReviewScreen> {
  final _titleController = TextEditingController();
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final state = context.read<AssessmentState>();
      await state.loadDraft(sessionId: widget.sessionId);
      _titleController.text = state.session?.title ?? "";
      if (!mounted) return;
      setState(() => _ready = true);
    });
  }

  @override
  void dispose() {
    _titleController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AssessmentState>();
    final theme = Theme.of(context);
    final session = state.session;
    if (!_ready || state.loading || session == null) {
      return Scaffold(appBar: AppBar(title: const Text("Review")), body: const Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text("Pre-submit review"),
        actions: [
          IconButton(tooltip: "Discard draft", onPressed: () => _discard(context), icon: const Icon(Icons.delete_outline)),
        ],
      ),
      body: SafeArea(
        child: ListView(keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag, 
          padding: AppTokens.pagePadding,
          children: [
            Text("Label this assessment", style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: AppTokens.space8),
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                labelText: "Assessment name",
                hintText: "Neighborhood Pantry Kit - Dec 2026",
                border: OutlineInputBorder(),
              ),
              onChanged: (v) => context.read<AssessmentState>().setTitle(v),
            ),
            const SizedBox(height: AppTokens.space24),
            ...state.pillars.map((pillar) {
              final pillarQuestions = state.questions.where((q) => q.pillarId == pillar.id).toList();
              final answered = pillarQuestions.where((q) => state.responseFor(q.id) != null).length;
              final allDone = answered == pillarQuestions.length;
              return Card(
                margin: const EdgeInsets.only(bottom: AppTokens.space12),
                child: Padding(
                  padding: AppTokens.cardPadding,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(child: Text(pillar.title, style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700))),
                          Chip(label: Text("$answered/${pillarQuestions.length}"), visualDensity: VisualDensity.compact),
                        ],
                      ),
                      const SizedBox(height: AppTokens.space8),
                      LinearProgressIndicator(value: pillarQuestions.isEmpty ? 0 : answered / pillarQuestions.length, minHeight: 6),
                      const SizedBox(height: AppTokens.space8),
                      Wrap(
                        spacing: AppTokens.space8,
                        children: [
                          for (var i = 0; i < pillarQuestions.length; i++)
                            _QuestionChip(
                              index: state.questions.indexOf(pillarQuestions[i]),
                              answered: state.responseFor(pillarQuestions[i].id) != null,
                              number: i + 1,
                            ),
                        ],
                      ),
                      if (!allDone)
                        Padding(
                          padding: const EdgeInsets.only(top: AppTokens.space8),
                          child: Text("Tap an unanswered number to fill skipped items.", style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.error)),
                        ),
                    ],
                  ),
                ),
              );
            }),
            const SizedBox(height: AppTokens.space8),
            Text("Answered ${state.answeredCount} of ${state.totalCount}", style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
            const SizedBox(height: AppTokens.space12),
            FilledButton.icon(
              onPressed: () async {
                await context.read<AssessmentState>().completeAssessment();
                if (!context.mounted) return;
                Navigator.of(context).pushReplacementNamed(AppRoutes.resultsReport);
              },
              icon: const Icon(Icons.assessment_outlined),
              label: const Text("Submit & view results"),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _discard(BuildContext context) async {
    final ok = await ConfirmDialog.show(
      context,
      title: "Discard draft?",
      message: "This will permanently remove all answers and notes in this assessment.",
      confirmLabel: "Discard",
      destructive: true,
    );
    if (!ok || !context.mounted) return;
    await context.read<AssessmentState>().discardDraft();
    if (!context.mounted) return;
    Navigator.of(context).pushReplacementNamed(AppRoutes.assessmentWizard);
  }
}

class _QuestionChip extends StatelessWidget {
  final int index;
  final bool answered;
  final int number;
  const _QuestionChip({required this.index, required this.answered, required this.number});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return InkWell(
      onTap: () => Navigator.of(context).pushNamed(
        AppRoutes.assessmentWizard,
        arguments: AssessmentWizardArgs(initialIndex: index),
      ),
      child: Semantics(
        label: answered ? "Question $number answered" : "Question $number unanswered",
        child: Container(
          constraints: const BoxConstraints(minWidth: 48, minHeight: 48),
          decoration: BoxDecoration(
            color: answered ? scheme.primaryContainer : scheme.errorContainer,
            borderRadius: BorderRadius.circular(8),
          ),
          alignment: Alignment.center,
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(answered ? Icons.check : Icons.error_outline, size: 14, color: answered ? scheme.onPrimaryContainer : scheme.onErrorContainer),
              const SizedBox(width: 4),
              Text(
                "$number",
                style: TextStyle(color: answered ? scheme.onPrimaryContainer : scheme.onErrorContainer, fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

