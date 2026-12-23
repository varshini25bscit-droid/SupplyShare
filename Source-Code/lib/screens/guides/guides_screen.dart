import "package:flutter/material.dart";
import "package:provider/provider.dart";

import "../../app_routes.dart";
import "../../core/theme/app_tokens.dart";
import "../../data/seed/resource_seed.dart";
import "../../domain/models/models.dart";
import "../../state/checklist_state.dart";

enum GuideFilter { all, prevention, readiness, action }

class GuidesScreen extends StatefulWidget {
  const GuidesScreen({super.key});

  @override
  State<GuidesScreen> createState() => _GuidesScreenState();
}

class _GuidesScreenState extends State<GuidesScreen> {
  final _searchController = TextEditingController();
  GuideFilter _filter = GuideFilter.all;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final query = _searchController.text.trim().toLowerCase();
    final guides = ResourceSeedData.guides.where((g) {
      final tagMatch = _filter == GuideFilter.all || _focusMatches(g.focusTag, _filter);
      final textMatch = query.isEmpty ||
          g.title.toLowerCase().contains(query) ||
          g.summary.toLowerCase().contains(query) ||
          g.tags.any((t) => t.toLowerCase().contains(query)) ||
          g.steps.any((s) => s.toLowerCase().contains(query));
      return tagMatch && textMatch;
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text("Resource Guides")),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppTokens.space16, AppTokens.space12, AppTokens.space16, AppTokens.space8),
              child: TextField(
                controller: _searchController,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(
                  hintText: "Search guides, tags, or steps",
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchController.text.isEmpty
                      ? null
                      : IconButton(
                          onPressed: () {
                            _searchController.clear();
                            setState(() {});
                          },
                          icon: const Icon(Icons.clear),
                        ),
                  border: const OutlineInputBorder(),
                  isDense: true,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppTokens.space16),
              child: SizedBox(
                height: 58,
                child: ListView(keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag, 
                  scrollDirection: Axis.horizontal,
                  children: [
                    for (final f in GuideFilter.values)
                      Padding(
                        padding: const EdgeInsets.only(right: AppTokens.space8),
                        child: FilterChip(
                          label: Text(_filterLabel(f)),
                          selected: _filter == f,
                          onSelected: (_) => setState(() => _filter = f),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: AppTokens.space8),
            Expanded(
              child: guides.isEmpty
                  ? Center(
                      child: Padding(
                        padding: const EdgeInsets.all(AppTokens.space24),
                        child: Text("No guides match this search.", style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
                      ),
                    )
                  : ListView.separated(keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag, 
                      padding: const EdgeInsets.fromLTRB(AppTokens.space16, 0, AppTokens.space16, AppTokens.space24),
                      itemCount: guides.length,
                      separatorBuilder: (_, __) => const SizedBox(height: AppTokens.space8),
                      itemBuilder: (context, index) {
                        final guide = guides[index];
                        return _GuideCard(guide: guide);
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  bool _focusMatches(FocusTag tag, GuideFilter filter) {
    switch (filter) {
      case GuideFilter.all:
        return true;
      case GuideFilter.prevention:
        return tag == FocusTag.prevention;
      case GuideFilter.readiness:
        return tag == FocusTag.readiness;
      case GuideFilter.action:
        return tag == FocusTag.action;
    }
  }

  String _filterLabel(GuideFilter filter) {
    switch (filter) {
      case GuideFilter.all:
        return "All";
      case GuideFilter.prevention:
        return "Prevention";
      case GuideFilter.readiness:
        return "Readiness";
      case GuideFilter.action:
        return "Action";
    }
  }
}

class _GuideCard extends StatelessWidget {
  final ResourceGuide guide;
  const _GuideCard({required this.guide});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: InkWell(
        onTap: () => Navigator.of(context).pushNamed(
          AppRoutes.guideDetail,
          arguments: GuideDetailArgs(guideId: guide.id),
        ),
        borderRadius: BorderRadius.circular(AppTokens.radiusLg),
        child: Padding(
          padding: AppTokens.cardPadding,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  _FocusBadge(tag: guide.focusTag),
                  const Spacer(),
                  Row(
                    children: [
                      const Icon(Icons.format_list_numbered, size: 16),
                      const SizedBox(width: AppTokens.space4),
                      Text("${guide.steps.length} steps", style: theme.textTheme.labelSmall),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: AppTokens.space8),
              Text(guide.title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              const SizedBox(height: AppTokens.space4),
              Text(guide.summary, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
              const SizedBox(height: AppTokens.space12),
              Wrap(
                spacing: AppTokens.space8,
                children: [for (final tag in guide.tags.take(4)) Chip(label: Text(tag), visualDensity: VisualDensity.compact)],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class GuideDetailScreen extends StatelessWidget {
  final String? guideId;
  const GuideDetailScreen({super.key, this.guideId});

  @override
  Widget build(BuildContext context) {
    final guideIdValue = guideId ?? ModalRoute.of(context)?.settings.arguments;
    ResourceGuide? guide;
    if (guideIdValue is String) {
      for (final g in ResourceSeedData.guides) {
        if (g.id == guideIdValue) guide = g;
      }
    } else if (guideIdValue is GuideDetailArgs) {
      for (final g in ResourceSeedData.guides) {
        if (g.id == guideIdValue.guideId) guide = g;
      }
    }
    final resolvedGuide = guide ?? ResourceSeedData.guides.first;

    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final doItems = resolvedGuide.steps.where(_isDoStep).toList();
    final avoidItems = resolvedGuide.steps.where(_isAvoidStep).toList();
    final normalSteps = resolvedGuide.steps.where((s) => !_isDoStep(s) && !_isAvoidStep(s)).toList();

    return Scaffold(
      appBar: AppBar(title: Text(resolvedGuide.title)),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _createTask(context, resolvedGuide),
        icon: const Icon(Icons.add_task),
        label: const Text("Add to checklist"),
      ),
      body: SafeArea(
        child: ListView(keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag, 
          padding: const EdgeInsets.fromLTRB(AppTokens.space16, AppTokens.space12, AppTokens.space16, AppTokens.space96),
          children: [
            _FocusBadge(tag: resolvedGuide.focusTag),
            const SizedBox(height: AppTokens.space12),
            Text(resolvedGuide.summary, style: theme.textTheme.bodyLarge),
            const SizedBox(height: AppTokens.space12),
            Wrap(spacing: AppTokens.space8, children: [for (final tag in resolvedGuide.tags) Chip(label: Text(tag), visualDensity: VisualDensity.compact)]),
            const SizedBox(height: AppTokens.space16),
            _DetailSection(
              title: "Steps",
              icon: Icons.format_list_numbered,
              children: normalSteps.isEmpty
                  ? [const Text("Follow the Do/Avoid highlights below.")]
                  : [for (var i = 0; i < normalSteps.length; i++) _StepRow(number: i + 1, text: normalSteps[i])],
            ),
            if (doItems.isNotEmpty)
              _DetailSection(
                title: "Do",
                icon: Icons.check_circle_outline,
                color: scheme.tertiary,
                children: [for (final s in doItems) _Highlight(text: s, color: scheme.tertiaryContainer, textColor: scheme.onTertiaryContainer)],
              ),
            if (avoidItems.isNotEmpty)
              _DetailSection(
                title: "Avoid",
                icon: Icons.block,
                color: scheme.error,
                children: [for (final s in avoidItems) _Highlight(text: s, color: scheme.errorContainer, textColor: scheme.onErrorContainer)],
              ),
            const SizedBox(height: AppTokens.space16),
            Container(
              padding: const EdgeInsets.all(AppTokens.space12),
              decoration: BoxDecoration(color: scheme.errorContainer, borderRadius: BorderRadius.circular(AppTokens.radiusMd)),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(Icons.warning_amber_rounded, color: scheme.onErrorContainer),
                  const SizedBox(width: AppTokens.space12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text("Safety note", style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700, color: scheme.onErrorContainer)),
                        const SizedBox(height: AppTokens.space4),
                        Text(resolvedGuide.safetyNote, style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onErrorContainer)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppTokens.space24),
            FilledButton.icon(
              onPressed: () => _createTask(context, resolvedGuide),
              icon: const Icon(Icons.add_task),
              label: const Text("Create related checklist task"),
            ),
          ],
        ),
      ),
    );
  }

  bool _isDoStep(String s) {
    final t = s.toLowerCase();
    return t.startsWith("keep ") || t.startsWith("use ") || t.startsWith("wash") || t.startsWith("write ") || t.startsWith("ask ") || t.startsWith("log ") || t.startsWith("confirm ") || t.startsWith("set ") || t.startsWith("define ") || t.startsWith("apply ") || t.startsWith("store ") || t.startsWith("only ");
  }

  bool _isAvoidStep(String s) {
    final t = s.toLowerCase();
    return t.contains("never") || t.contains("do not") || t.contains("avoid") || t.contains("do not guess") || t.contains("cannot confirm");
  }

  Future<void> _createTask(BuildContext context, ResourceGuide guide) async {
    final priority = switch (guide.focusTag) {
      FocusTag.prevention => ChecklistPriority.high,
      FocusTag.readiness => ChecklistPriority.medium,
      FocusTag.action => ChecklistPriority.critical,
    };
    final item = await context.read<ChecklistState>().addCustom(
      title: guide.title,
      category: _focusLabel(guide.focusTag),
      priority: priority,
      timeframe: guide.focusTag == FocusTag.action ? "Today" : "This week",
      notes: "Guide steps: ${guide.steps.join(' ')} Safety: ${guide.safetyNote}",
    );
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text("Added '${item.title}' to your checklist."),
        action: SnackBarAction(label: "Undo", onPressed: () => context.read<ChecklistState>().delete(item.id)),
      ),
    );
  }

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
}

class _FocusBadge extends StatelessWidget {
  final FocusTag tag;
  const _FocusBadge({required this.tag});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final (IconData icon, Color bg, Color fg, String label) = switch (tag) {
      FocusTag.prevention => (Icons.shield_outlined, scheme.secondaryContainer, scheme.onSecondaryContainer, "Prevention"),
      FocusTag.readiness => (Icons.inventory_2_outlined, scheme.tertiaryContainer, scheme.onTertiaryContainer, "Readiness"),
      FocusTag.action => (Icons.bolt_outlined, scheme.primaryContainer, scheme.onPrimaryContainer, "Action"),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppTokens.space12, vertical: AppTokens.space4),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(AppTokens.radiusSm)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [Icon(icon, size: 16, color: fg), const SizedBox(width: AppTokens.space8), Text(label, style: Theme.of(context).textTheme.labelMedium?.copyWith(color: fg, fontWeight: FontWeight.w700))],
      ),
    );
  }
}

class _DetailSection extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color? color;
  final List<Widget> children;
  const _DetailSection({required this.title, required this.icon, this.color, required this.children});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTokens.space16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(children: [Icon(icon, color: color ?? theme.colorScheme.primary), const SizedBox(width: AppTokens.space8), Text(title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, color: color))]),
          const SizedBox(height: AppTokens.space8),
          ...children,
        ],
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  final int number;
  final String text;
  const _StepRow({required this.number, required this.text});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTokens.space8),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          CircleAvatar(radius: 14, child: Text("$number", style: const TextStyle(fontSize: 12, fontWeight: FontWeight.bold))),
          const SizedBox(width: AppTokens.space12),
          Expanded(child: Text(text)),
        ],
      ),
    );
  }
}

class _Highlight extends StatelessWidget {
  final String text;
  final Color color;
  final Color textColor;
  const _Highlight({required this.text, required this.color, required this.textColor});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppTokens.space8),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(AppTokens.space12),
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(AppTokens.radiusMd)),
        child: Text(text, style: TextStyle(color: textColor)),
      ),
    );
  }
}


