import 'package:material_ui/material_ui.dart';

import '../../constants/app_constants.dart';
import '../../models/priority_recommendation.dart';
import '../../theme/app_colors.dart';
import '../../widgets/common/app_empty_state.dart';
import '../../widgets/common/responsive_container.dart';

/// Displays prioritized preparedness recommendations with one-tap actions.
class RecommendationsScreen extends StatelessWidget {
  const RecommendationsScreen({
    super.key,
    required this.recommendations,
    required this.onAction,
  });

  final List<PriorityRecommendation> recommendations;
  final void Function(RecommendationTarget target) onAction;

  String _priorityLabel(RecommendationPriority priority) => switch (priority) {
        RecommendationPriority.high => 'High Priority',
        RecommendationPriority.medium => 'Medium Priority',
        RecommendationPriority.low => 'Low Priority',
      };

  Color _priorityColor(
    RecommendationPriority priority,
    ColorScheme colorScheme,
  ) =>
      switch (priority) {
        RecommendationPriority.high => AppColors.error,
        RecommendationPriority.medium => AppColors.warning,
        RecommendationPriority.low => colorScheme.secondary,
      };

  String _actionLabel(RecommendationTarget target) => switch (target) {
        RecommendationTarget.assessment => 'Open Assessment',
        RecommendationTarget.checklist => 'Open Checklist',
        RecommendationTarget.supplies => 'Manage Supplies',
      };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Priority Recommendations'),
      ),
      body: recommendations.isEmpty
          ? const ResponsiveContainer(
              maxWidth: 720,
              child: AppEmptyState(
                icon: Icons.verified_rounded,
                title: 'All caught up',
                message:
                    'Your assessment, checklist, and supplies are in great shape.',
              ),
            )
          : ListView.separated(
              padding: const EdgeInsets.all(AppConstants.spaceLg),
              itemCount: recommendations.length,
              separatorBuilder: (_, _) =>
                  const SizedBox(height: AppConstants.spaceMd),
              itemBuilder: (context, index) {
                final rec = recommendations[index];
                final badgeColor = _priorityColor(rec.priority, colorScheme);

                return Card(
                  child: Padding(
                    padding: const EdgeInsets.all(AppConstants.spaceLg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Wrap(
                          spacing: AppConstants.spaceSm,
                          runSpacing: AppConstants.spaceXs,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            Chip(
                              label: Text(_priorityLabel(rec.priority)),
                              backgroundColor:
                                  badgeColor.withValues(alpha: 0.14),
                              labelStyle: theme.textTheme.labelSmall?.copyWith(
                                color: badgeColor,
                              ),
                            ),
                            Chip(label: Text(rec.category)),
                          ],
                        ),
                        const SizedBox(height: AppConstants.spaceMd),
                        Text(rec.title, style: theme.textTheme.titleMedium),
                        const SizedBox(height: AppConstants.spaceXs),
                        Text(rec.description, style: theme.textTheme.bodyMedium),
                        const SizedBox(height: AppConstants.spaceMd),
                        Align(
                          alignment: Alignment.centerRight,
                          child: OutlinedButton.icon(
                            onPressed: () {
                              Navigator.of(context).pop();
                              onAction(rec.target);
                            },
                            icon: const Icon(Icons.arrow_forward_rounded),
                            label: Text(_actionLabel(rec.target)),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
