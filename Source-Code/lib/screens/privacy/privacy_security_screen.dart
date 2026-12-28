import 'package:material_ui/material_ui.dart';

import '../../constants/app_constants.dart';
import '../../services/privacy_service.dart';
import '../../theme/app_colors.dart';
import '../../widgets/common/responsive_container.dart';

/// Privacy & Security settings screen giving users control over offline-only
/// storage, export redaction, and safe local data erasure.
class PrivacySecurityScreen extends StatefulWidget {
  const PrivacySecurityScreen({
    super.key,
    required this.privacyService,
    this.onDataCleared,
  });

  final PrivacyService privacyService;
  final Future<void> Function()? onDataCleared;

  @override
  State<PrivacySecurityScreen> createState() => _PrivacySecurityScreenState();
}

class _PrivacySecurityScreenState extends State<PrivacySecurityScreen> {
  Future<void> _resetAllData() async {
    final prefs = widget.privacyService.preferences;
    if (prefs.confirmBeforeReset) {
      final confirmed = await showDialog<bool>(
        context: context,
        builder: (dialogContext) => AlertDialog(
          title: const Text('Reset All Local Data'),
          content: const Text(
            'This removes all locally stored assessments, supplies, share logs, and custom checklist items from this device.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Reset'),
            ),
          ],
        ),
      );
      if (confirmed != true) return;
    }

    await widget.privacyService.clearAllLocalData();
    if (widget.onDataCleared != null) {
      await widget.onDataCleared!();
    }
    if (!mounted) return;
    setState(() {});
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('All local SupplyShare data has been cleared.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final prefs = widget.privacyService.preferences;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Privacy & Security'),
      ),
      body: SingleChildScrollView(
        child: ResponsiveContainer(
          maxWidth: 720,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                color: colorScheme.primaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(AppConstants.spaceLg),
                  child: Row(
                    children: [
                      Icon(
                        Icons.verified_user_rounded,
                        size: 32,
                        color: colorScheme.secondary,
                      ),
                      const SizedBox(width: AppConstants.spaceMd),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Offline-First & Private',
                              style: theme.textTheme.titleMedium?.copyWith(
                                color: colorScheme.onPrimaryContainer,
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              'Your supplies, checklists, and assessments stay on this device with zero cloud tracking.',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: colorScheme.onPrimaryContainer,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: AppConstants.spaceLg),
              Card(
                child: Column(
                  children: [
                    SwitchListTile(
                      value: prefs.offlineOnlyMode,
                      onChanged: (value) async {
                        await widget.privacyService.updatePreferences(
                          prefs.copyWith(offlineOnlyMode: value),
                        );
                        if (mounted) setState(() {});
                      },
                      title: const Text('Offline-only storage'),
                      subtitle: const Text(
                        'Keep all records stored strictly in local device files.',
                      ),
                    ),
                    const Divider(),
                    SwitchListTile(
                      value: prefs.redactRecipientNotesInExports,
                      onChanged: (value) async {
                        await widget.privacyService.updatePreferences(
                          prefs.copyWith(redactRecipientNotesInExports: value),
                        );
                        if (mounted) setState(() {});
                      },
                      title: const Text('Redact recipient notes in exports'),
                      subtitle: const Text(
                        'Omit personal recipient details when copying supply summaries.',
                      ),
                    ),
                    const Divider(),
                    SwitchListTile(
                      value: prefs.confirmBeforeReset,
                      onChanged: (value) async {
                        await widget.privacyService.updatePreferences(
                          prefs.copyWith(confirmBeforeReset: value),
                        );
                        if (mounted) setState(() {});
                      },
                      title: const Text('Confirm before clearing data'),
                      subtitle: const Text(
                        'Require confirmation before erasing local records.',
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppConstants.spaceXl),
              OutlinedButton.icon(
                onPressed: _resetAllData,
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.error,
                  side: const BorderSide(color: AppColors.error),
                ),
                icon: const Icon(Icons.delete_forever_rounded),
                label: const Text('Clear All Local Data'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
