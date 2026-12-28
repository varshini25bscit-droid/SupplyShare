import 'package:material_ui/material_ui.dart';

import '../../constants/app_constants.dart';
import '../../models/assessment_record.dart';
import '../../services/assessment_service.dart';
import '../../theme/app_colors.dart';
import '../../widgets/common/app_empty_state.dart';
import '../../widgets/common/responsive_container.dart';

/// Displays past preparedness assessments, category breakdown, and score trends.
class AssessmentHistoryScreen extends StatefulWidget {
  const AssessmentHistoryScreen({
    super.key,
    required this.assessmentService,
  });

  final AssessmentService assessmentService;

  @override
  State<AssessmentHistoryScreen> createState() =>
      _AssessmentHistoryScreenState();
}

class _AssessmentHistoryScreenState extends State<AssessmentHistoryScreen> {
  String _formatDate(DateTime dt) {
    final local = dt.toLocal();
    final month = local.month.toString().padLeft(2, '0');
    final day = local.day.toString().padLeft(2, '0');
    final hour = local.hour.toString().padLeft(2, '0');
    final min = local.minute.toString().padLeft(2, '0');
    return '${local.year}-$month-$day $hour:$min';
  }

  Future<void> _confirmClear() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Clear Assessment History'),
        content: const Text(
          'Remove all saved assessment records from local storage?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await widget.assessmentService.clearHistory();
      if (mounted) setState(() {});
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final records = widget.assessmentService.history;
    final delta = widget.assessmentService.scoreDeltaFromPrevious;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Assessment History'),
        actions: [
          if (records.isNotEmpty)
            IconButton(
              tooltip: 'Clear history',
              icon: const Icon(Icons.delete_sweep_rounded),
              onPressed: _confirmClear,
            ),
        ],
      ),
      body: records.isEmpty
          ? const ResponsiveContainer(
              maxWidth: 720,
              child: AppEmptyState(
                icon: Icons.history_rounded,
                title: 'No assessment history yet',
                message:
                    'Complete and save a preparedness assessment to track your readiness over time.',
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(AppConstants.spaceLg),
              itemCount: records.length + (delta != null ? 1 : 0),
              separatorBuilder: (_, _) =>
                  const SizedBox(height: AppConstants.spaceMd),
              itemBuilder: (context, index) {
                if (delta != null && index == 0) {
                  final positive = delta >= 0;
                  final trendColor =
                      positive ? AppColors.success : AppColors.warning;
                  return Card(
                    color: colorScheme.primaryContainer,
                    child: Padding(
                      padding: const EdgeInsets.all(AppConstants.spaceLg),
                      child: Row(
                        children: [
                          Icon(
                            positive
                                ? Icons.trending_up_rounded
                                : Icons.trending_down_rounded,
                            color: trendColor,
                          ),
                          const SizedBox(width: AppConstants.spaceMd),
                          Expanded(
                            child: Text(
                              'Latest change: ${positive ? '+' : ''}$delta% vs previous assessment',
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

                final recordIndex = delta != null ? index - 1 : index;
                final record = records[recordIndex];
                return _HistoryRecordCard(
                  record: record,
                  formattedDate: _formatDate(record.timestamp),
                );
              },
            ),
    );
  }
}

class _HistoryRecordCard extends StatelessWidget {
  const _HistoryRecordCard({
    required this.record,
    required this.formattedDate,
  });

  final AssessmentRecord record;
  final String formattedDate;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final scoreColor = record.scorePercent >= 80
        ? AppColors.success
        : record.scorePercent >= 40
            ? colorScheme.secondary
            : AppColors.warning;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spaceLg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  '${record.scorePercent}% Ready',
                  style: theme.textTheme.titleLarge?.copyWith(
                    color: scoreColor,
                  ),
                ),
                const Spacer(),
                Text(formattedDate, style: theme.textTheme.bodySmall),
              ],
            ),
            if (record.categoryScores.isNotEmpty) ...[
              const SizedBox(height: AppConstants.spaceMd),
              Wrap(
                spacing: AppConstants.spaceSm,
                runSpacing: AppConstants.spaceXs,
                children: [
                  for (final entry in record.categoryScores.entries)
                    Chip(
                      label: Text('${entry.key}: ${entry.value > 0 ? 'Ready' : 'Gap'}'),
                      backgroundColor: entry.value > 0
                          ? AppColors.success.withValues(alpha: 0.14)
                          : AppColors.warning.withValues(alpha: 0.14),
                      labelStyle: theme.textTheme.labelSmall?.copyWith(
                        color: entry.value > 0
                            ? AppColors.success
                            : AppColors.warning,
                      ),
                    ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
