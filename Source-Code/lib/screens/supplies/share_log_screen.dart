import 'package:material_ui/material_ui.dart';

import '../../constants/app_constants.dart';
import '../../services/share_log_service.dart';
import '../../widgets/common/app_empty_state.dart';
import '../../widgets/common/responsive_container.dart';

/// Screen for recording and reviewing responsible supply handoffs.
class ShareLogScreen extends StatefulWidget {
  const ShareLogScreen({
    super.key,
    required this.shareLogService,
  });

  final ShareLogService shareLogService;

  @override
  State<ShareLogScreen> createState() => _ShareLogScreenState();
}

class _ShareLogScreenState extends State<ShareLogScreen> {
  String _formatDate(DateTime dt) {
    final local = dt.toLocal();
    final month = local.month.toString().padLeft(2, '0');
    final day = local.day.toString().padLeft(2, '0');
    final hour = local.hour.toString().padLeft(2, '0');
    final min = local.minute.toString().padLeft(2, '0');
    return '${local.year}-$month-$day $hour:$min';
  }

  Future<void> _showRecordDialog() async {
    final nameController = TextEditingController();
    final qtyController = TextEditingController(text: '1');
    final unitController = TextEditingController(text: 'units');
    final noteController = TextEditingController();
    String? errorText;

    final saved = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Log Supply Handoff'),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      autofocus: true,
                      decoration: InputDecoration(
                        labelText: 'Supply name',
                        hintText: 'e.g. Bottled Water',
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
                    TextField(
                      controller: noteController,
                      decoration: const InputDecoration(
                        labelText: 'Recipient / group note (optional)',
                        hintText: 'e.g. Block B neighbor',
                      ),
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
                  onPressed: () async {
                    final name = nameController.text.trim();
                    final qty = int.tryParse(qtyController.text.trim()) ?? 0;
                    if (name.isEmpty) {
                      setDialogState(() {
                        errorText = 'Enter a supply name.';
                      });
                      return;
                    }
                    if (qty <= 0) {
                      setDialogState(() {
                        errorText = 'Quantity must be greater than 0.';
                      });
                      return;
                    }
                    await widget.shareLogService.recordShare(
                      supplyName: name,
                      quantityShared: qty,
                      unit: unitController.text,
                      recipientNote: noteController.text,
                    );
                    if (!dialogContext.mounted) return;
                    Navigator.of(dialogContext).pop(true);
                  },
                  child: const Text('Save'),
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
    noteController.dispose();

    if (saved == true && mounted) {
      setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final entries = widget.shareLogService.entries;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Share Log'),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showRecordDialog,
        icon: const Icon(Icons.add_rounded),
        label: const Text('Log Handoff'),
      ),
      body: entries.isEmpty
          ? const ResponsiveContainer(
              maxWidth: 720,
              child: AppEmptyState(
                icon: Icons.handshake_rounded,
                title: 'No handoffs logged yet',
                message:
                    'Record responsible supply shares to track what has been distributed.',
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.fromLTRB(
                AppConstants.spaceLg,
                AppConstants.spaceLg,
                AppConstants.spaceLg,
                88,
              ),
              itemCount: entries.length + 1,
              separatorBuilder: (_, _) =>
                  const SizedBox(height: AppConstants.spaceMd),
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Card(
                    color: colorScheme.primaryContainer,
                    child: Padding(
                      padding: const EdgeInsets.all(AppConstants.spaceLg),
                      child: Row(
                        children: [
                          Icon(
                            Icons.volunteer_activism_rounded,
                            color: colorScheme.secondary,
                          ),
                          const SizedBox(width: AppConstants.spaceMd),
                          Expanded(
                            child: Text(
                              '${widget.shareLogService.totalUnitsShared} total units shared across ${entries.length} handoff(s)',
                              style: theme.textTheme.titleSmall?.copyWith(
                                color: colorScheme.onPrimaryContainer,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  );
                }

                final entry = entries[index - 1];
                return Card(
                  child: ListTile(
                    leading: Container(
                      width: 42,
                      height: 42,
                      decoration: BoxDecoration(
                        color: colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(
                          AppConstants.radiusMd,
                        ),
                      ),
                      child: Icon(
                        Icons.swap_horiz_rounded,
                        color: colorScheme.secondary,
                      ),
                    ),
                    title: Text(
                      '${entry.supplyName} · ${entry.quantityShared} ${entry.unit}',
                      style: theme.textTheme.titleSmall,
                    ),
                    subtitle: Text(
                      entry.recipientNote.isEmpty
                          ? _formatDate(entry.timestamp)
                          : '${entry.recipientNote} · ${_formatDate(entry.timestamp)}',
                      style: theme.textTheme.bodySmall,
                    ),
                  ),
                );
              },
            ),
    );
  }
}
