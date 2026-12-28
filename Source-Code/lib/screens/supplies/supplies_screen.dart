import 'package:material_ui/material_ui.dart';

import '../../constants/app_constants.dart';
import '../../constants/app_strings.dart';
import '../../models/supply_item.dart';
import '../../services/supply_service.dart';
import '../../widgets/common/app_empty_state.dart';
import '../../widgets/common/responsive_container.dart';

enum _SupplyFilter { all, available }

/// Interactive shared supplies screen backed by [SupplyService].
class SuppliesScreen extends StatefulWidget {
  const SuppliesScreen({
    super.key,
    required this.supplyService,
  });

  final SupplyService supplyService;

  @override
  State<SuppliesScreen> createState() => _SuppliesScreenState();
}

class _SuppliesScreenState extends State<SuppliesScreen> {
  _SupplyFilter _filter = _SupplyFilter.all;

  List<SupplyItem> get _filteredItems {
    return switch (_filter) {
      _SupplyFilter.all => widget.supplyService.listItems(),
      _SupplyFilter.available => widget.supplyService.listAvailableItems(),
    };
  }

  Future<void> _showAddSupplyDialog() async {
    final nameController = TextEditingController();
    final qtyController = TextEditingController(text: '1');
    final unitController = TextEditingController(text: 'units');
    String? errorText;

    final added = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text(AppStrings.addSupply),
              content: Column(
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
                ],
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
                    widget.supplyService.addItem(
                      SupplyItem(
                        id: 'sup-${DateTime.now().microsecondsSinceEpoch}',
                        name: name,
                        quantity: qty,
                        unit: unitController.text.trim().isEmpty
                            ? 'units'
                            : unitController.text.trim(),
                      ),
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

    nameController.dispose();
    qtyController.dispose();
    unitController.dispose();

    if (added == true && mounted) {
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
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddSupplyDialog,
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
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppConstants.spaceLg,
                        vertical: AppConstants.spaceMd,
                      ),
                      child: Row(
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
                                Text(
                                  items[i].name,
                                  style: theme.textTheme.titleSmall,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  '${items[i].quantity} ${items[i].unit} · ${items[i].isAvailable ? 'Available' : 'Unavailable'}',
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
