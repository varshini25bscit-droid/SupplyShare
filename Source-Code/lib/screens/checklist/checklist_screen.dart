import "package:flutter/material.dart";
import "package:provider/provider.dart";

import "../../core/theme/app_tokens.dart";
import "../../core/theme/app_theme.dart";
import "../../domain/models/models.dart";
import "../../shared/widgets/priority_badge.dart";
import "../../shared/widgets/empty_state_view.dart";
import "../../state/checklist_state.dart";

class ChecklistScreen extends StatefulWidget {
  const ChecklistScreen({super.key});

  @override
  State<ChecklistScreen> createState() => _ChecklistScreenState();
}

class _ChecklistScreenState extends State<ChecklistScreen> {
  final _searchController = TextEditingController();
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      await context.read<ChecklistState>().load();
      if (!mounted) return;
      setState(() => _ready = true);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final state = context.watch<ChecklistState>();
    final theme = Theme.of(context);
    if (!_ready || state.loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final filtered = state.filtered;
    return Scaffold(
      appBar: AppBar(
        title: const Text("Follow-Up Checklist"),
        actions: [
          IconButton(
            tooltip: "Clear filters",
            onPressed: state.clearFilters,
            icon: const Icon(Icons.filter_alt_off_outlined),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _openItemSheet(context),
        child: const Icon(Icons.add),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppTokens.space16, AppTokens.space12, AppTokens.space16, 0),
              child: _SummaryHeader(state: state),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(AppTokens.space16, AppTokens.space12, AppTokens.space16, AppTokens.space8),
              child: TextField(
                controller: _searchController,
                decoration: InputDecoration(
                  hintText: "Search titles and notes",
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: _searchController.text.isEmpty
                      ? null
                      : IconButton(
                          onPressed: () {
                            _searchController.clear();
                            state.setSearch("");
                          },
                          icon: const Icon(Icons.clear),
                        ),
                  border: const OutlineInputBorder(),
                  isDense: true,
                ),
                onChanged: state.setSearch,
              ),
            ),
            SizedBox(
              height: 58,
              child: ListView(keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag, 
                padding: const EdgeInsets.symmetric(horizontal: AppTokens.space16),
                scrollDirection: Axis.horizontal,
                children: [
                  for (final status in ChecklistStatusFilter.values)
                    Padding(
                      padding: const EdgeInsets.only(right: AppTokens.space8),
                      child: FilterChip(
                        label: Text(_statusLabel(status)),
                        selected: state.statusFilter == status,
                        onSelected: (_) => state.setStatus(status),
                      ),
                    ),
                  const VerticalDivider(width: AppTokens.space16),
                  for (final priority in ChecklistPriority.values)
                    Padding(
                      padding: const EdgeInsets.only(right: AppTokens.space8),
                      child: FilterChip(
                        label: Text(_priorityLabel(priority)),
                        selected: state.priorityFilters.contains(priority),
                        onSelected: (_) => state.togglePriority(priority),
                      ),
                    ),
                  const VerticalDivider(width: AppTokens.space16),
                  for (final category in state.allCategories)
                    Padding(
                      padding: const EdgeInsets.only(right: AppTokens.space8),
                      child: FilterChip(
                        label: Text(category, overflow: TextOverflow.ellipsis),
                        selected: state.categoryFilters.contains(category),
                        onSelected: (_) => state.toggleCategory(category),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: AppTokens.space8),
            Expanded(
              child: filtered.isEmpty
                  ? EmptyStateView(
                      icon: Icons.checklist_outlined,
                      title: "No matching actions",
                      message: state.items.isEmpty
                          ? "Complete an assessment or add a custom follow-up to get started."
                          : "Try clearing filters or searching for a different term.",
                      actionLabel: "Add custom item",
                      onAction: () => _openItemSheet(context),
                    )
                  : ListView.separated(keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag, 
                      padding: const EdgeInsets.fromLTRB(AppTokens.space16, 0, AppTokens.space16, AppTokens.space88),
                      itemCount: filtered.length,
                      separatorBuilder: (_, __) => const SizedBox(height: AppTokens.space8),
                      itemBuilder: (context, index) {
                        final item = filtered[index];
                        return Dismissible(
                          key: ValueKey(item.id),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: AppTokens.space16),
                            color: theme.colorScheme.errorContainer,
                            child: Icon(Icons.delete_outline, color: theme.colorScheme.onErrorContainer),
                          ),
                          confirmDismiss: (_) async => true,
                          onDismissed: (_) async {
                            final removed = await context.read<ChecklistState>().delete(item.id);
                            if (!context.mounted || removed == null) return;
                            ScaffoldMessenger.of(context).clearSnackBars();
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: const Text("Follow-up deleted."),
                                action: SnackBarAction(
                                  label: "Undo",
                                  onPressed: () => context.read<ChecklistState>().restore(removed),
                                ),
                              ),
                            );
                          },
                          child: _ChecklistTile(item: item),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }

  String _statusLabel(ChecklistStatusFilter status) {
    switch (status) {
      case ChecklistStatusFilter.all:
        return "All";
      case ChecklistStatusFilter.open:
        return "Open";
      case ChecklistStatusFilter.done:
        return "Done";
    }
  }

  String _priorityLabel(ChecklistPriority priority) {
    switch (priority) {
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

  void _openItemSheet(BuildContext context, {ChecklistItem? item}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (sheetContext) => _ItemSheet(
        item: item,
        onSave: (data) async {
          final state = context.read<ChecklistState>();
          if (item == null) {
            await state.addCustom(
              title: data.title,
              category: data.category,
              priority: data.priority,
              timeframe: data.timeframe,
              notes: data.notes,
            );
          } else {
            await state.update(item.copyWith(
              title: data.title,
              category: data.category,
              priority: data.priority,
              timeframe: data.timeframe,
              notes: data.notes,
            ));
          }
          if (sheetContext.mounted) Navigator.of(sheetContext).pop();
        },
      ),
    );
  }
}

class _SummaryHeader extends StatelessWidget {
  final ChecklistState state;
  const _SummaryHeader({required this.state});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Expanded(child: _StatCard(label: "Open", value: "${state.openCount}", color: theme.colorScheme.primary)),
        const SizedBox(width: AppTokens.space8),
        Expanded(child: _StatCard(label: "Completed", value: "${state.completedCount}", color: theme.colorScheme.tertiary)),
        const SizedBox(width: AppTokens.space8),
        Expanded(child: _StatCard(label: "Critical left", value: "${state.criticalRemaining}", color: context.readiness.critical)),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  const _StatCard({required this.label, required this.value, required this.color});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppTokens.space12),
        child: Column(
          children: [
            Text(value, style: Theme.of(context).textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold, color: color)),
            const SizedBox(height: AppTokens.space4),
            Text(label, style: Theme.of(context).textTheme.labelSmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant), textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }
}

class _ChecklistTile extends StatelessWidget {
  final ChecklistItem item;
  const _ChecklistTile({required this.item});

  @override
  Widget build(BuildContext context) {
    final state = context.read<ChecklistState>();
    final theme = Theme.of(context);
    return Card(
      child: ListTile(
        leading: Checkbox(
          value: item.isCompleted,
          onChanged: (_) => state.toggleComplete(item.id),
        ),
        title: Text(
          item.title,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
            decoration: item.isCompleted ? TextDecoration.lineThrough : null,
            color: item.isCompleted ? theme.colorScheme.onSurfaceVariant : null,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: AppTokens.space4),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [PriorityBadge(level: _prioritySeverity(item.priority)), const SizedBox(width: AppTokens.space8), Text(item.timeframe, style: theme.textTheme.labelSmall)]),
              Text(item.category, style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
              if (item.notes.trim().isNotEmpty) ...[
                const SizedBox(height: AppTokens.space4),
                Text(item.notes, style: theme.textTheme.bodySmall, maxLines: 2, overflow: TextOverflow.ellipsis),
              ],
              if (item.completedAt != null)
                Padding(
                  padding: const EdgeInsets.only(top: AppTokens.space4),
                  child: Text("Completed ${_formatDate(item.completedAt!)}", style: theme.textTheme.labelSmall?.copyWith(color: theme.colorScheme.primary)),
                ),
            ],
          ),
        ),
        trailing: IconButton(
          tooltip: "Edit",
          onPressed: () {
            final sheetContext = context;
            showModalBottomSheet(
              context: sheetContext,
              isScrollControlled: true,
              showDragHandle: true,
              builder: (_) => _ItemSheet(
                item: item,
                onSave: (data) async {
                  await state.update(item.copyWith(
                    title: data.title,
                    category: data.category,
                    priority: data.priority,
                    timeframe: data.timeframe,
                    notes: data.notes,
                  ));
                  if (sheetContext.mounted) Navigator.of(sheetContext).pop();
                },
              ),
            );
          },
          icon: const Icon(Icons.edit_outlined),
        ),
      ),
    );
  }

  SeverityLevel _prioritySeverity(ChecklistPriority priority) {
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

  String _formatDate(DateTime dt) {
    final local = dt.toLocal();
    return "${local.year}-${local.month.toString().padLeft(2, '0')}-${local.day.toString().padLeft(2, '0')} ${local.hour.toString().padLeft(2, '0')}:${local.minute.toString().padLeft(2, '0')}";
  }
}

class _ItemFormData {
  final String title;
  final String category;
  final ChecklistPriority priority;
  final String timeframe;
  final String notes;
  const _ItemFormData({required this.title, required this.category, required this.priority, required this.timeframe, required this.notes});
}

class _ItemSheet extends StatefulWidget {
  final ChecklistItem? item;
  final Future<void> Function(_ItemFormData data) onSave;
  const _ItemSheet({required this.onSave, this.item});

  @override
  State<_ItemSheet> createState() => _ItemSheetState();
}

class _ItemSheetState extends State<_ItemSheet> {
  late final TextEditingController _title;
  late final TextEditingController _category;
  late final TextEditingController _timeframe;
  late final TextEditingController _notes;
  late ChecklistPriority _priority;

  @override
  void initState() {
    super.initState();
    final item = widget.item;
    _title = TextEditingController(text: item?.title ?? "");
    _category = TextEditingController(text: item?.category ?? "General");
    _timeframe = TextEditingController(text: item?.timeframe ?? "This week");
    _notes = TextEditingController(text: item?.notes ?? "");
    _priority = item?.priority ?? ChecklistPriority.medium;
  }

  @override
  void dispose() {
    _title.dispose();
    _category.dispose();
    _timeframe.dispose();
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.only(
        left: AppTokens.space16,
        right: AppTokens.space16,
        top: AppTokens.space8,
        bottom: MediaQuery.viewInsetsOf(context).bottom + AppTokens.space16,
      ),
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(widget.item == null ? "Add follow-up" : "Edit follow-up", style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
            const SizedBox(height: AppTokens.space16),
            TextField(controller: _title, decoration: const InputDecoration(labelText: "Title", border: OutlineInputBorder())),
            const SizedBox(height: AppTokens.space12),
            TextField(controller: _category, decoration: const InputDecoration(labelText: "Category", border: OutlineInputBorder())),
            const SizedBox(height: AppTokens.space12),
            DropdownButtonFormField<ChecklistPriority>(
              value: _priority,
              decoration: const InputDecoration(labelText: "Priority", border: OutlineInputBorder()),
              items: const [
                DropdownMenuItem(value: ChecklistPriority.critical, child: Text("Critical")),
                DropdownMenuItem(value: ChecklistPriority.high, child: Text("High")),
                DropdownMenuItem(value: ChecklistPriority.medium, child: Text("Medium")),
                DropdownMenuItem(value: ChecklistPriority.low, child: Text("Low")),
              ],
              onChanged: (v) => setState(() => _priority = v ?? ChecklistPriority.medium),
            ),
            const SizedBox(height: AppTokens.space12),
            TextField(controller: _timeframe, decoration: const InputDecoration(labelText: "Timeframe", border: OutlineInputBorder())),
            const SizedBox(height: AppTokens.space12),
            TextField(controller: _notes, minLines: 2, maxLines: 4, decoration: const InputDecoration(labelText: "Notes", border: OutlineInputBorder())),
            const SizedBox(height: AppTokens.space16),
            FilledButton(
              onPressed: () async {
                if (_title.text.trim().isEmpty) return;
                await widget.onSave(_ItemFormData(
                  title: _title.text,
                  category: _category.text,
                  priority: _priority,
                  timeframe: _timeframe.text,
                  notes: _notes.text,
                ));
              },
              child: Text(widget.item == null ? "Add item" : "Save changes"),
            ),
          ],
        ),
      ),
    );
  }
}


