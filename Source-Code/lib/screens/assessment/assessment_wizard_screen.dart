import "package:flutter/material.dart";
import "package:provider/provider.dart";

import "../../app_routes.dart";
import "../../core/theme/app_tokens.dart";
import "../../data/seed/seed_data.dart";
import "../../domain/models/models.dart";
import "../../shared/widgets/confirm_dialog.dart";
import "../../state/assessment_state.dart";

class AssessmentWizardScreen extends StatefulWidget {
  final String? sessionId;
  final int? initialIndex;
  const AssessmentWizardScreen({super.key, this.sessionId, this.initialIndex});

  @override
  State<AssessmentWizardScreen> createState() => _AssessmentWizardScreenState();
}

class _AssessmentWizardScreenState extends State<AssessmentWizardScreen> {
  final _pageController = PageController();
  final _noteController = TextEditingController();
  final _noteFocus = FocusNode();

  late final List<AssessmentPillar> _pillars;
  late final List<AssessmentQuestion> _questions;
  int _index = 0;
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    _pillars = List.of(SeedData.pillars);
    _questions = List.of(SeedData.questions);
    _index = widget.initialIndex ?? 0;
    if (_index < 0 || _index >= _questions.length) _index = 0;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final state = context.read<AssessmentState>();
      await state.loadDraft(sessionId: widget.sessionId);
      if (!mounted) return;
      setState(() => _ready = true);
      _syncNoteForCurrent();
    });
  }

  @override
  void dispose() {
    _noteController.dispose();
    _noteFocus.dispose();
    _pageController.dispose();
    super.dispose();
  }

  AssessmentQuestion get _current => _questions[_index];

  QuestionResponse? _responseFor(String id) => context.read<AssessmentState>().responseFor(id);

  int get _answeredCount => context.watch<AssessmentState>().answeredCount;

  double get _progress => _questions.isEmpty ? 0 : _answeredCount / _questions.length;

  String _pillarTitle(String pillarId) {
    for (final p in _pillars) {
      if (p.id == pillarId) return p.title;
    }
    return pillarId;
  }

  FocusTag _pillarFocus(String pillarId) {
    for (final p in _pillars) {
      if (p.id == pillarId) return p.focusTag;
    }
    return FocusTag.readiness;
  }

  int _pillarAnsweredCount(String pillarId) {
    final state = context.read<AssessmentState>();
    return _questions.where((q) => q.pillarId == pillarId && state.responseFor(q.id) != null).length;
  }

  int _pillarTotalCount(String pillarId) {
    return _questions.where((q) => q.pillarId == pillarId).length;
  }

  void _syncNoteForCurrent() {
    final note = _responseFor(_current.id)?.note ?? "";
    if (_noteController.text != note) {
      _noteController.text = note;
      _noteController.selection = TextSelection.collapsed(offset: _noteController.text.length);
    }
  }

  Future<void> _selectAnswer(AnswerValue value) async {
    await context.read<AssessmentState>().setAnswer(_current.id, value, note: _noteController.text);
    if (!mounted) return;
    setState(() {});
  }

  Future<void> _saveNote() async {
    await context.read<AssessmentState>().setNote(_current.id, _noteController.text);
  }

  void _goTo(int next) {
    if (next < 0 || next >= _questions.length) return;
    _saveNote();
    _noteFocus.unfocus();
    setState(() => _index = next);
    _syncNoteForCurrent();
    _pageController.animateToPage(
      next,
      duration: const Duration(milliseconds: 280),
      curve: Curves.easeInOut,
    );
  }

  void _next() {
    if (_index < _questions.length - 1) {
      _goTo(_index + 1);
    } else {
      Navigator.of(context).pushNamed(AppRoutes.preSubmitReview);
    }
  }

  void _prev() {
    if (_index > 0) _goTo(_index - 1);
  }

  Future<void> _discard() async {
    final ok = await ConfirmDialog.show(
      context,
      title: "Discard draft?",
      message: "This will permanently remove all answers and notes in this assessment.",
      confirmLabel: "Discard",
      destructive: true,
    );
    if (!ok || !mounted) return;
    await context.read<AssessmentState>().discardDraft();
    if (!mounted) return;
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final state = context.watch<AssessmentState>();
    if (!_ready || state.loading || state.session == null) {
      return Scaffold(appBar: AppBar(title: const Text("Assessment")), body: const Center(child: CircularProgressIndicator()));
    }

    final q = _current;
    final pillarName = _pillarTitle(q.pillarId);
    final focus = _pillarFocus(q.pillarId);
    final selected = state.responseFor(q.id)?.value;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Assessment"),
        actions: [
          IconButton(tooltip: "Discard draft", onPressed: _discard, icon: const Icon(Icons.delete_outline)),
          Padding(
            padding: const EdgeInsets.only(right: AppTokens.space16),
            child: Center(child: Text("$_answeredCount/${_questions.length}", style: theme.textTheme.labelLarge)),
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppTokens.space16, AppTokens.space8, AppTokens.space16, 0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(AppTokens.radiusSm),
                          child: LinearProgressIndicator(value: _progress, minHeight: 8),
                        ),
                      ),
                      const SizedBox(width: AppTokens.space12),
                      Text("${(_progress * 100).round()}%", style: theme.textTheme.labelLarge?.copyWith(fontWeight: FontWeight.w700)),
                    ],
                  ),
                  const SizedBox(height: AppTokens.space12),
                  SizedBox(
                    height: 58,
                    child: ListView.separated(keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag, 
                      scrollDirection: Axis.horizontal,
                      itemCount: _pillars.length,
                      separatorBuilder: (_, __) => const SizedBox(width: AppTokens.space8),
                      itemBuilder: (context, i) {
                        final p = _pillars[i];
                        final active = p.id == q.pillarId;
                        final done = _pillarAnsweredCount(p.id) == _pillarTotalCount(p.id) && _pillarTotalCount(p.id) > 0;
                        return FilterChip(
                          selected: active,
                          showCheckmark: done,
                          label: Text(p.title, overflow: TextOverflow.ellipsis),
                          onSelected: (_) {
                            final target = _questions.indexWhere((qq) => qq.pillarId == p.id);
                            if (target >= 0) _goTo(target);
                          },
                        );
                      },
                    ),
                  ),
                  if (state.saving)
                    Padding(
                      padding: const EdgeInsets.only(top: AppTokens.space8),
                      child: Text("Saving draft...", style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppTokens.space8),
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: _questions.length,
                onPageChanged: (i) {
                  setState(() => _index = i);
                  _syncNoteForCurrent();
                },
                itemBuilder: (context, index) {
                  final question = _questions[index];
                  final questionSelected = state.responseFor(question.id)?.value;
                  return SingleChildScrollView(
                    padding: AppTokens.pagePadding,
                    child: _QuestionCard(
                      question: question,
                      pillarName: _pillarTitle(question.pillarId),
                      focus: _pillarFocus(question.pillarId),
                      selected: questionSelected,
                      onSelect: _selectAnswer,
                      noteController: _noteController,
                      noteFocus: _noteFocus,
                      noteEnabled: index == _index,
                      onNoteCommit: _saveNote,
                    ),
                  );
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(AppTokens.space16, AppTokens.space8, AppTokens.space16, AppTokens.space16),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _index == 0 ? null : _prev,
                      icon: const Icon(Icons.arrow_back),
                      label: const Text("Previous"),
                    ),
                  ),
                  const SizedBox(width: AppTokens.space12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _next,
                      icon: Icon(_index == _questions.length - 1 ? Icons.fact_check_outlined : Icons.arrow_forward),
                      label: Text(_index == _questions.length - 1 ? "Review" : "Next"),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuestionCard extends StatelessWidget {
  final AssessmentQuestion question;
  final String pillarName;
  final FocusTag focus;
  final AnswerValue? selected;
  final Future<void> Function(AnswerValue) onSelect;
  final TextEditingController noteController;
  final FocusNode noteFocus;
  final bool noteEnabled;
  final Future<void> Function() onNoteCommit;

  const _QuestionCard({
    required this.question,
    required this.pillarName,
    required this.focus,
    required this.selected,
    required this.onSelect,
    required this.noteController,
    required this.noteFocus,
    required this.noteEnabled,
    required this.onNoteCommit,
  });

  String _focusLabel(FocusTag tag) {
    switch (tag) {
      case FocusTag.prevention:
        return "Prevention";
      case FocusTag.readiness:
        return "Readiness";
      case FocusTag.action:
        return "Action";
    }
  }

  IconData _focusIcon(FocusTag tag) {
    switch (tag) {
      case FocusTag.prevention:
        return Icons.shield_outlined;
      case FocusTag.readiness:
        return Icons.inventory_2_outlined;
      case FocusTag.action:
        return Icons.bolt_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: AppTokens.space8,
          runSpacing: AppTokens.space8,
          children: [
            Chip(avatar: Icon(_focusIcon(focus), size: 18), label: Text(_focusLabel(focus)), visualDensity: VisualDensity.compact),
            Chip(label: Text(pillarName), visualDensity: VisualDensity.compact),
          ],
        ),
        const SizedBox(height: AppTokens.space12),
        Text(question.prompt, style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700, height: 1.25)),
        const SizedBox(height: AppTokens.space12),
        Card(
          child: ExpansionTile(
            tilePadding: const EdgeInsets.symmetric(horizontal: AppTokens.space16),
            childrenPadding: const EdgeInsets.fromLTRB(AppTokens.space16, 0, AppTokens.space16, AppTokens.space16),
            leading: Icon(Icons.info_outline, color: scheme.primary),
            title: const Text("Why this matters"),
            children: [
              Align(alignment: Alignment.centerLeft, child: Text(question.whyItMatters, style: theme.textTheme.bodyMedium)),
            ],
          ),
        ),
        const SizedBox(height: AppTokens.space12),
        Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppTokens.space12),
          decoration: BoxDecoration(color: scheme.secondaryContainer, borderRadius: BorderRadius.circular(AppTokens.radiusMd)),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(Icons.tips_and_updates_outlined, color: scheme.onSecondaryContainer),
              const SizedBox(width: AppTokens.space12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text("Quick safety tip", style: theme.textTheme.labelLarge?.copyWith(color: scheme.onSecondaryContainer, fontWeight: FontWeight.w700)),
                    const SizedBox(height: AppTokens.space4),
                    Text(question.actionTip, style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSecondaryContainer)),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppTokens.space16),
        Text("Your answer", style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: AppTokens.space8),
        _AnswerOption(value: AnswerValue.yes, groupValue: selected, icon: Icons.check_circle_outline, label: "Yes", description: "In place and ready", onSelect: onSelect),
        const SizedBox(height: AppTokens.space8),
        _AnswerOption(value: AnswerValue.partial, groupValue: selected, icon: Icons.remove_circle_outline, label: "Partial", description: "Started, but incomplete", onSelect: onSelect),
        const SizedBox(height: AppTokens.space8),
        _AnswerOption(value: AnswerValue.no, groupValue: selected, icon: Icons.cancel_outlined, label: "No", description: "Not in place yet", onSelect: onSelect),
        const SizedBox(height: AppTokens.space8),
        _AnswerOption(value: AnswerValue.notApplicable, groupValue: selected, icon: Icons.not_interested, label: "N/A", description: "Does not apply to this context", onSelect: onSelect),
        const SizedBox(height: AppTokens.space16),
        Text("Note (optional)", style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700)),
        const SizedBox(height: AppTokens.space8),
        TextField(
          controller: noteController,
          focusNode: noteFocus,
          enabled: noteEnabled,
          minLines: 2,
          maxLines: 4,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => onNoteCommit(),
          onEditingComplete: onNoteCommit,
          decoration: const InputDecoration(
            hintText: "Add supply-specific details (location, quantity, who is responsible...)",
            border: OutlineInputBorder(),
          ),
        ),
      ],
    );
  }
}

class _AnswerOption extends StatelessWidget {
  final AnswerValue value;
  final AnswerValue? groupValue;
  final IconData icon;
  final String label;
  final String description;
  final Future<void> Function(AnswerValue) onSelect;

  const _AnswerOption({
    required this.value,
    required this.groupValue,
    required this.icon,
    required this.label,
    required this.description,
    required this.onSelect,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final selected = value == groupValue;
    final scheme = theme.colorScheme;
    final bg = selected ? scheme.primaryContainer : scheme.surface;
    final fg = selected ? scheme.onPrimaryContainer : scheme.onSurface;
    return Semantics(
      selected: selected,
      button: true,
      label: "$label. $description",
      child: InkWell(
        borderRadius: BorderRadius.circular(AppTokens.radiusMd),
        onTap: () => onSelect(value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          padding: const EdgeInsets.all(AppTokens.space12),
          decoration: BoxDecoration(
            color: bg,
            borderRadius: BorderRadius.circular(AppTokens.radiusMd),
            border: Border.all(color: selected ? scheme.primary : scheme.outlineVariant, width: selected ? 2 : 1),
          ),
          child: Row(
            children: [
              Icon(icon, color: selected ? scheme.primary : scheme.onSurfaceVariant),
              const SizedBox(width: AppTokens.space12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(label, style: theme.textTheme.titleSmall?.copyWith(color: fg, fontWeight: FontWeight.w700)),
                    const SizedBox(height: 2),
                    Text(description, style: theme.textTheme.bodySmall?.copyWith(color: selected ? fg : scheme.onSurfaceVariant)),
                  ],
                ),
              ),
              Radio<AnswerValue>(value: value, groupValue: groupValue, onChanged: (_) => onSelect(value)),
            ],
          ),
        ),
      ),
    );
  }
}


