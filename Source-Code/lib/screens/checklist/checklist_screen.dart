import 'package:material_ui/material_ui.dart';

import '../../constants/app_constants.dart';
import '../../constants/app_strings.dart';
import '../../models/checklist_item.dart';
import '../../services/checklist_service.dart';
import '../../services/debouncer.dart';
import '../../theme/app_colors.dart';
import '../../widgets/common/app_empty_state.dart';
import '../../widgets/common/responsive_container.dart';

enum _ChecklistFilter { all, pending, done, highPriority }

/// Full interactive manager for saved preparedness checklist items.
class ChecklistScreen extends StatefulWidget {
  const ChecklistScreen({
    super.key,
    required this.checklistService,
  });

  final ChecklistService checklistService;

  @override
  State<ChecklistScreen> createState() => _ChecklistScreenState();
}

class _ChecklistScreenState extends State<ChecklistScreen> {
  _ChecklistFilter _filter = _ChecklistFilter.all;
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();
  final Debouncer _searchDebouncer = Debouncer();

  List<ChecklistItem> get _filteredItems {
    return widget.checklistService.searchAndFilter(
      query: _searchQuery,
      isDone: switch (_filter) {
        _ChecklistFilter.pending => false,
        _ChecklistFilter.done => true,
        _ => null,
      },
      highPriorityOnly: _filter == _ChecklistFilter.highPriority,
    );
  }

  @override
  void dispose() {
    _searchDebouncer.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _showTemplatePicker() async {
    final selected = await showDialog<String>(
      context: context,
      builder: (dialogContext) => SimpleDialog(
        title: const Text('Add Kit Template'),
        children: [
          for (final name in ChecklistService.templates.keys)
            SimpleDialogOption(
              onPressed: () => Navigator.of(dialogContext).pop(name),
              child: Text(name),
            ),
        ],
      ),
    );
    if (selected == null || !mounted) return;
    final added = widget.checklistService.applyTemplate(selected);
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          added > 0
              ? 'Added $added item(s) from $selected.'
              : 'All items from $selected are already in your checklist.',
        ),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _clearCompleted() {
    final removed = widget.checklistService.clearCompleted();
    if (removed == 0) return;
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Cleared $removed completed item(s).'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> _showAddDialog() async {
    final titleController = TextEditingController();
    final categoryController = TextEditingController(text: 'Essentials');
    bool isHighPriority = false;
    String? errorText;

    final added = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text(AppStrings.addItem),
              content: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextField(
                    controller: titleController,
                    autofocus: true,
                    decoration: InputDecoration(
                      labelText: 'Checklist item',
                      hintText: 'e.g. Spare phone charger',
                      errorText: errorText,
                    ),
                  ),
                  const SizedBox(height: AppConstants.spaceMd),
                  TextField(
                    controller: categoryController,
                    decoration: const InputDecoration(
                      labelText: 'Category',
                      hintText: 'e.g. Safety, Essentials, Health',
                    ),
                  ),
                  const SizedBox(height: AppConstants.spaceSm),
                  CheckboxListTile(
                    contentPadding: EdgeInsets.zero,
                    value: isHighPriority,
                    onChanged: (value) {
                      setDialogState(() => isHighPriority = value ?? false);
                    },
                    title: const Text('High priority'),
                  ),
                ],
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    if (titleController.text.trim().isEmpty) {
                      setDialogState(() {
                        errorText = 'Please enter an item name.';
                      });
                      return;
                    }
                    widget.checklistService.addItem(
                      titleController.text,
                      category: categoryController.text,
                      isHighPriority: isHighPriority,
                    );
                    Navigator.of(dialogContext).pop(true);
                  },
                  child: const Text('Add'),
                ),
              ],
            );
          },
        );
      },
    );

    titleController.dispose();
    categoryController.dispose();

    if (added == true && mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final items = _filteredItems;
    final completed = widget.checklistService.completedCount;
    final total = widget.checklistService.totalCount;

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.checklistHeading),
        actions: [
          IconButton(
            tooltip: 'Add kit template',
            icon: const Icon(Icons.playlist_add_rounded),
            onPressed: _showTemplatePicker,
          ),
          if (completed > 0)
            IconButton(
              tooltip: 'Clear completed',
              icon: const Icon(Icons.cleaning_services_rounded),
              onPressed: _clearCompleted,
            ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddDialog,
        icon: const Icon(Icons.add_rounded),
        label: const Text(AppStrings.addItem),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 84),
        child: ResponsiveContainer(
          maxWidth: 720,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                '$completed of $total items completed',
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: AppConstants.spaceSm),
              ClipRRect(
                borderRadius: BorderRadius.circular(AppConstants.radiusPill),
                child: LinearProgressIndicator(
                  value: widget.checklistService.completionRatio,
                  minHeight: 8,
                  backgroundColor: Theme.of(context).colorScheme.primaryContainer,
                ),
              ),
              const SizedBox(height: AppConstants.spaceMd),
              TextField(
                controller: _searchController,
                onChanged: (value) {
                  _searchDebouncer.run(() {
                    if (mounted) setState(() => _searchQuery = value);
                  });
                },
                decoration: InputDecoration(
                  hintText: 'Search checklist...',
                  prefixIcon: const Icon(Icons.search_rounded),
                  suffixIcon: _searchQuery.isEmpty
                      ? null
                      : IconButton(
                          tooltip: 'Clear search',
                          icon: const Icon(Icons.close_rounded),
                          onPressed: () {
                            _searchController.clear();
                            setState(() => _searchQuery = '');
                          },
                        ),
                ),
              ),
              const SizedBox(height: AppConstants.spaceMd),
              Wrap(
                spacing: AppConstants.spaceSm,
                runSpacing: AppConstants.spaceSm,
                children: [
                  ChoiceChip(
                    label: const Text('All'),
                    selected: _filter == _ChecklistFilter.all,
                    onSelected: (_) =>
                        setState(() => _filter = _ChecklistFilter.all),
                  ),
                  ChoiceChip(
                    label: const Text('Pending'),
                    selected: _filter == _ChecklistFilter.pending,
                    onSelected: (_) =>
                        setState(() => _filter = _ChecklistFilter.pending),
                  ),
                  ChoiceChip(
                    label: const Text('Done'),
                    selected: _filter == _ChecklistFilter.done,
                    onSelected: (_) =>
                        setState(() => _filter = _ChecklistFilter.done),
                  ),
                  ChoiceChip(
                    label: const Text('High Priority'),
                    selected: _filter == _ChecklistFilter.highPriority,
                    onSelected: (_) => setState(
                      () => _filter = _ChecklistFilter.highPriority,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppConstants.spaceLg),
              if (items.isEmpty)
                const AppEmptyState(
                  icon: Icons.checklist_rounded,
                  title: AppStrings.emptyChecklistTitle,
                  message: AppStrings.emptyChecklistMessage,
                )
              else
                for (var i = 0; i < items.length; i++) ...[
                  Card(
                    key: ValueKey<String>(items[i].id),
                    clipBehavior: Clip.antiAlias,
                    child: CheckboxListTile(
                      value: items[i].isDone,
                      onChanged: (_) {
                        setState(() {
                          widget.checklistService.toggleItem(items[i].id);
                        });
                      },
                      title: Text(
                        items[i].title,
                        style: theme.textTheme.titleSmall?.copyWith(
                          decoration: items[i].isDone
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                      subtitle: Text(
                        items[i].isHighPriority
                            ? '${items[i].category} · High Priority'
                            : items[i].category,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: items[i].isHighPriority
                              ? AppColors.warning
                              : null,
                        ),
                      ),
                      secondary: IconButton(
                        tooltip: 'Remove item',
                        icon: const Icon(Icons.delete_outline_rounded),
                        onPressed: () {
                          setState(() {
                            widget.checklistService.removeItem(items[i].id);
                          });
                        },
                      ),
                      controlAffinity: ListTileControlAffinity.leading,
                    ),
                  ),
                  if (i < items.length - 1)
                    const SizedBox(height: AppConstants.spaceSm),
                ],
            ],
          ),
        ),
      ),
    );
  }
}
