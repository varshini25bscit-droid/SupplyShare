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
    final result = await showDialog<
        ({String name, int qty, String unit, String note})>(
      context: context,
      builder: (_) => const _RecordShareDialog(),
    );
    if (result == null) return;
    await widget.shareLogService.recordShare(
      supplyName: result.name,
      quantityShared: result.qty,
      unit: result.unit,
      recipientNote: result.note,
    );
    if (mounted) setState(() {});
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

class _RecordShareDialog extends StatefulWidget {
  const _RecordShareDialog();

  @override
  State<_RecordShareDialog> createState() => _RecordShareDialogState();
}

class _RecordShareDialogState extends State<_RecordShareDialog> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _qtyController = TextEditingController(text: '1');
  final TextEditingController _unitController =
      TextEditingController(text: 'units');
  final TextEditingController _noteController = TextEditingController();
  String? _errorText;

  @override
  void dispose() {
    _nameController.dispose();
    _qtyController.dispose();
    _unitController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _nameController.text.trim();
    final qty = int.tryParse(_qtyController.text.trim()) ?? 0;
    if (name.isEmpty) {
      setState(() => _errorText = 'Enter a supply name.');
      return;
    }
    if (qty <= 0) {
      setState(() => _errorText = 'Quantity must be greater than 0.');
      return;
    }
    Navigator.of(context)
        .pop<({String name, int qty, String unit, String note})>((
      name: name,
      qty: qty,
      unit: _unitController.text,
      note: _noteController.text,
    ));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Log Supply Handoff'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameController,
              autofocus: true,
              decoration: InputDecoration(
                labelText: 'Supply name',
                hintText: 'e.g. Bottled Water',
                errorText: _errorText,
              ),
            ),
            const SizedBox(height: AppConstants.spaceMd),
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _qtyController,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(labelText: 'Quantity'),
                  ),
                ),
                const SizedBox(width: AppConstants.spaceMd),
                Expanded(
                  child: TextField(
                    controller: _unitController,
                    decoration: const InputDecoration(labelText: 'Unit'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppConstants.spaceMd),
            TextField(
              controller: _noteController,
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
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        ElevatedButton(
          onPressed: _submit,
          child: const Text('Save'),
        ),
      ],
    );
  }
}
