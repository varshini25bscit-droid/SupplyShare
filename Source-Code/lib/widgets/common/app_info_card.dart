import 'package:material_ui/material_ui.dart';

import '../../constants/app_constants.dart';

/// Rounded card featuring a tinted icon badge, readable title, and description.
class AppInfoCard extends StatelessWidget {
  const AppInfoCard({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    this.accentColor,
  });

  final IconData icon;
  final String title;
  final String description;
  final Color? accentColor;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;
    final iconColor = accentColor ?? colorScheme.secondary;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(AppConstants.spaceLg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: AppConstants.iconBadgeSize,
              height: AppConstants.iconBadgeSize,
              decoration: BoxDecoration(
                color: colorScheme.primaryContainer,
                borderRadius: BorderRadius.circular(AppConstants.radiusMd),
              ),
              child: Icon(
                icon,
                size: AppConstants.featureIconSize,
                color: iconColor,
              ),
            ),
            const SizedBox(height: AppConstants.spaceMd + 2),
            Text(title, style: textTheme.titleMedium),
            const SizedBox(height: AppConstants.spaceXs + 2),
            Text(description, style: textTheme.bodyMedium),
          ],
        ),
      ),
    );
  }
}
