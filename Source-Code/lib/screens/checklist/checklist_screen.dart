import 'package:material_ui/material_ui.dart';

import '../../constants/app_constants.dart';
import '../../constants/app_strings.dart';
import '../../models/checklist_item.dart';
import '../../services/checklist_service.dart';
import '../../widgets/common/app_empty_state.dart';
import '../../widgets/common/responsive_container.dart';

enum _ChecklistFilter { all, pending, done }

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

  List<ChecklistItem> get _filteredItems {
    final all = widget.checklistService.listItems();
    return switch (_filter) {
      _ChecklistFilter.all => all,
      _ChecklistFilter.pending => all.where((item) => !item.isDone).toList(),
      _ChecklistFilter.done => all.where((item) => item.isDone).toList(),
    };
  }

  Future<void> _showAddDialog() async {
    final titleController = TextEditingController();
    final categoryController = TextEditingController(text: 'Essentials');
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
                        items[i].category,
                        style: theme.textTheme.bodySmall,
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
