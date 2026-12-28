import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../constants/app_constants.dart';
import '../../constants/app_strings.dart';
import '../../models/supply_item.dart';
import '../../services/debouncer.dart';
import '../../services/share_log_service.dart';
import '../../services/supply_service.dart';
import '../../theme/app_colors.dart';
import '../../widgets/common/app_empty_state.dart';
import '../../widgets/common/responsive_container.dart';
import 'share_log_screen.dart';

enum _SupplyFilter { all, available }

/// Interactive shared supplies screen backed by [SupplyService].
class SuppliesScreen extends StatefulWidget {
  const SuppliesScreen({
    super.key,
    required this.supplyService,
    this.shareLogService,
  });

  final SupplyService supplyService;
  final ShareLogService? shareLogService;

  @override
  State<SuppliesScreen> createState() => _SuppliesScreenState();
}

class _SuppliesScreenState extends State<SuppliesScreen> {
  _SupplyFilter _filter = _SupplyFilter.all;
  String _selectedCategory = 'All';
  String _searchQuery = '';
  final TextEditingController _searchController = TextEditingController();
  final Debouncer _searchDebouncer = Debouncer();

  static const _categories = ['All', 'Essentials', 'Water', 'Health', 'Safety'];

  List<SupplyItem> get _filteredItems {
    return widget.supplyService.searchAndFilter(
      query: _searchQuery,
      category: _selectedCategory,
      availableOnly: _filter == _SupplyFilter.available,
    );
  }

  @override
  void dispose() {
    _searchDebouncer.dispose();
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _showShareSummary() async {
    final summary = ShareLogService.formatAvailableSummary(
      widget.supplyService.listItems(),
    );
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Available Supply Summary'),
        content: SelectableText(summary),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
          ElevatedButton.icon(
            onPressed: () async {
              await Clipboard.setData(ClipboardData(text: summary));
              if (!dialogContext.mounted) return;
              Navigator.of(dialogContext).pop();
              if (!mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Supply summary copied to clipboard.'),
                  behavior: SnackBarBehavior.floating,
                ),
              );
            },
            icon: const Icon(Icons.copy_rounded, size: 18),
            label: const Text('Copy'),
          ),
        ],
      ),
    );
  }

  Future<void> _showSupplyDialog({SupplyItem? existing}) async {
    final nameController = TextEditingController(text: existing?.name ?? '');
    final qtyController = TextEditingController(
      text: (existing?.quantity ?? 1).toString(),
    );
    final unitController = TextEditingController(
      text: existing?.unit ?? 'units',
    );
    String selectedCategory = existing?.category ?? 'Essentials';
    String selectedCondition = existing?.condition ?? 'Sealed';
    String? errorText;

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(existing == null ? AppStrings.addSupply : 'Edit Supply'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      autofocus: true,
                      decoration: InputDecoration(
                        labelText: 'Item name',
                        hintText: 'e.g. Water bottles',
                        errorText: errorText,
                      ),
                    ),
                    const SizedBox(height: AppConstants.spaceMd),
                    Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: qtyController,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                              labelText: 'Quantity',
                            ),
                          ),
                        ),
                        const SizedBox(width: AppConstants.spaceMd),
                        Expanded(
                          child: TextField(
                            controller: unitController,
                            decoration: const InputDecoration(
                              labelText: 'Unit',
                            ),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: AppConstants.spaceMd),
                    DropdownButtonFormField<String>(
                      initialValue: selectedCategory,
                      decoration: const InputDecoration(labelText: 'Category'),
                      items: const [
                        DropdownMenuItem(value: 'Essentials', child: Text('Essentials')),
                        DropdownMenuItem(value: 'Water', child: Text('Water')),
                        DropdownMenuItem(value: 'Health', child: Text('Health')),
                        DropdownMenuItem(value: 'Safety', child: Text('Safety')),
                      ],
                      onChanged: (value) {
                        if (value != null) selectedCategory = value;
                      },
                    ),
                    const SizedBox(height: AppConstants.spaceMd),
                    DropdownButtonFormField<String>(
                      initialValue: selectedCondition,
                      decoration: const InputDecoration(labelText: 'Condition'),
                      items: const [
                        DropdownMenuItem(value: 'Sealed', child: Text('Sealed')),
                        DropdownMenuItem(value: 'Good', child: Text('Good')),
                        DropdownMenuItem(value: 'Needs Check', child: Text('Needs Check')),
                      ],
                      onChanged: (value) {
                        if (value != null) selectedCondition = value;
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.of(dialogContext).pop(false),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () {
                    final name = nameController.text.trim();
                    final qty = int.tryParse(qtyController.text.trim()) ?? -1;
                    if (name.isEmpty) {
                      setDialogState(() {
                        errorText = 'Enter a supply name.';
                      });
                      return;
                    }
                    if (qty < 0) {
                      setDialogState(() {
                        errorText = 'Enter a valid quantity (0 or more).';
                      });
                      return;
                    }
                    final item = SupplyItem(
                      id: existing?.id ??
                          'sup-${DateTime.now().microsecondsSinceEpoch}',
                      name: name,
                      quantity: qty,
                      unit: unitController.text.trim().isEmpty
                          ? 'units'
                          : unitController.text.trim(),
                      category: selectedCategory,
                      condition: selectedCondition,
                      isAvailable: existing?.isAvailable ?? qty > 0,
                    );
                    if (existing == null) {
                      widget.supplyService.addItem(item);
                    } else {
                      widget.supplyService.updateItem(item);
                    }
                    Navigator.of(dialogContext).pop(true);
                  },
                  child: Text(existing == null ? 'Add' : 'Save'),
                ),
              ],
            );
          },
        );
      },
    );

    nameController.dispose();
    qtyController.dispose();
    unitController.dispose();

    if (saved == true && mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final items = _filteredItems;

    return Scaffold(
      appBar: AppBar(
        title: const Text(AppStrings.suppliesTitle),
        actions: [
          if (widget.shareLogService != null)
            IconButton(
              tooltip: 'Share Log',
              icon: const Icon(Icons.history_edu_rounded),
              onPressed: () {
                Navigator.of(context).push<void>(
                  MaterialPageRoute(
                    builder: (_) => ShareLogScreen(
                      shareLogService: widget.shareLogService!,
                    ),
                  ),
                );
              },
            ),
          IconButton(
            tooltip: 'Share summary',
            icon: const Icon(Icons.share_rounded),
            onPressed: _showShareSummary,
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showSupplyDialog(),
        icon: const Icon(Icons.add_rounded),
        label: const Text(AppStrings.addSupply),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.only(bottom: 84),
        child: ResponsiveContainer(
          maxWidth: 720,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextField(
                controller: _searchController,
                onChanged: (value) {
                  _searchDebouncer.run(() {
                    if (mounted) setState(() => _searchQuery = value);
                  });
                },
                decoration: InputDecoration(
                  hintText: 'Search supplies or category...',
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
                    selected: _filter == _SupplyFilter.all,
                    onSelected: (_) =>
                        setState(() => _filter = _SupplyFilter.all),
                  ),
                  ChoiceChip(
                    label: const Text('Available'),
                    selected: _filter == _SupplyFilter.available,
                    onSelected: (_) =>
                        setState(() => _filter = _SupplyFilter.available),
                  ),
                ],
              ),
              const SizedBox(height: AppConstants.spaceSm),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final category in _categories) ...[
                      ChoiceChip(
                        label: Text(category),
                        selected: _selectedCategory == category,
                        onSelected: (_) =>
                            setState(() => _selectedCategory = category),
                      ),
                      const SizedBox(width: AppConstants.spaceSm),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: AppConstants.spaceLg),
              if (items.isEmpty)
                const AppEmptyState(
                  icon: Icons.inventory_2_outlined,
                  title: AppStrings.emptySuppliesTitle,
                  message: AppStrings.emptySuppliesMessage,
                )
              else
                for (var i = 0; i < items.length; i++) ...[
                  Card(
                    key: ValueKey<String>(items[i].id),
                    child: Padding(
                      padding: const EdgeInsets.all(AppConstants.spaceMd),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 44,
                                height: 44,
                                decoration: BoxDecoration(
                                  color: colorScheme.primaryContainer,
                                  borderRadius: BorderRadius.circular(
                                    AppConstants.radiusMd,
                                  ),
                                ),
                                child: Icon(
                                  Icons.inventory_2_rounded,
                                  color: colorScheme.secondary,
                                ),
                              ),
                              const SizedBox(width: AppConstants.spaceMd),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        Flexible(
                                          child: Text(
                                            items[i].name,
                                            style: theme.textTheme.titleSmall,
                                            overflow: TextOverflow.ellipsis,
                                          ),
                                        ),
                                        if (items[i].quantity <= 2) ...[
                                          const SizedBox(
                                            width: AppConstants.spaceSm,
                                          ),
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 8,
                                              vertical: 2,
                                            ),
                                            decoration: BoxDecoration(
                                              color: AppColors.warning
                                                  .withValues(alpha: 0.14),
                                              borderRadius:
                                                  BorderRadius.circular(
                                                AppConstants.radiusPill,
                                              ),
                                            ),
                                            child: Text(
                                              'Low Stock',
                                              style: theme.textTheme.labelSmall
                                                  ?.copyWith(
                                                color: AppColors.warning,
                                              ),
                                            ),
                                          ),
                                        ],
                                      ],
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${items[i].quantity} ${items[i].unit} · ${items[i].category} · ${items[i].condition}',
                                      style: theme.textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              Switch(
                                value: items[i].isAvailable,
                                onChanged: (_) {
                                  setState(() {
                                    widget.supplyService
                                        .toggleAvailability(items[i].id);
                                  });
                                },
                              ),
                            ],
                          ),
                          const SizedBox(height: AppConstants.spaceSm),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              IconButton(
                                tooltip: 'Decrease quantity',
                                icon: const Icon(Icons.remove_circle_outline_rounded),
                                onPressed: items[i].quantity > 0
                                    ? () {
                                        setState(() {
                                          widget.supplyService
                                              .adjustQuantity(items[i].id, -1);
                                        });
                                      }
                                    : null,
                              ),
                              Text(
                                '${items[i].quantity}',
                                style: theme.textTheme.titleSmall,
                              ),
                              IconButton(
                                tooltip: 'Increase quantity',
                                icon: const Icon(Icons.add_circle_outline_rounded),
                                onPressed: () {
                                  setState(() {
                                    widget.supplyService
                                        .adjustQuantity(items[i].id, 1);
                                  });
                                },
                              ),
                              IconButton(
                                tooltip: 'Edit supply',
                                icon: const Icon(Icons.edit_outlined),
                                onPressed: () =>
                                    _showSupplyDialog(existing: items[i]),
                              ),
                              IconButton(
                                tooltip: 'Remove supply',
                                icon: const Icon(Icons.delete_outline_rounded),
                                onPressed: () {
                                  setState(() {
                                    widget.supplyService.removeItem(items[i].id);
                                  });
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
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
