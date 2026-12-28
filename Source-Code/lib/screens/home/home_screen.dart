import 'package:material_ui/material_ui.dart';

import '../../constants/app_constants.dart';
import '../../constants/app_strings.dart';
import '../../theme/app_colors.dart';
import '../../widgets/common/app_info_card.dart';
import '../../widgets/common/responsive_container.dart';

/// Initial responsive landing screen for supplyshare.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: const EdgeInsets.all(6),
              decoration: BoxDecoration(
                color: AppColors.lightBlue.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(AppConstants.radiusSm),
              ),
              child: const Icon(
                Icons.inventory_2_rounded,
                size: 20,
                color: AppColors.skyBlue,
              ),
            ),
            const SizedBox(width: AppConstants.spaceMd),
            const Flexible(
              child: Text(
                AppConstants.appName,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
      ),
      body: SingleChildScrollView(
        child: ResponsiveContainer(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _HeroBanner(isDark: theme.brightness == Brightness.dark),
              const SizedBox(height: AppConstants.spaceXxl),
              Text(
                AppStrings.overviewHeading,
                style: theme.textTheme.headlineSmall,
              ),
              const SizedBox(height: AppConstants.spaceXs),
              Text(
                AppStrings.overviewSubtitle,
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: AppConstants.spaceLg),
              const _FeatureCardGrid(),
              const SizedBox(height: AppConstants.spaceXxl),
              Card(
                color: colorScheme.primaryContainer,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(AppConstants.radiusLg),
                  side: BorderSide(
                    color: colorScheme.secondary.withValues(alpha: 0.25),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppConstants.spaceLg,
                    vertical: AppConstants.spaceMd + 2,
                  ),
                  child: Row(
                    children: [
                      Icon(
                        Icons.verified_rounded,
                        color: colorScheme.secondary,
                        size: AppConstants.featureIconSize,
                      ),
                      const SizedBox(width: AppConstants.spaceMd),
                      Expanded(
                        child: Text(
                          AppStrings.setupReadyMessage,
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: colorScheme.onPrimaryContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeroBanner extends StatelessWidget {
  const _HeroBanner({required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Container(
      decoration: BoxDecoration(
        gradient: isDark ? AppColors.heroGradientDark : AppColors.heroGradient,
        borderRadius: BorderRadius.circular(AppConstants.radiusXl),
        boxShadow: [
          BoxShadow(
            color: AppColors.navy.withValues(alpha: isDark ? 0.35 : 0.16),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: LayoutBuilder(
        builder: (context, constraints) {
          final isCompact = constraints.maxWidth < AppConstants.compactBreakpoint;
          final padding = isCompact ? AppConstants.spaceXl : AppConstants.spaceXxl;

          final content = Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: AppConstants.spaceMd,
                  vertical: AppConstants.spaceXs + 2,
                ),
                decoration: BoxDecoration(
                  color: AppColors.white.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(AppConstants.radiusPill),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.auto_awesome_rounded,
                      size: 14,
                      color: AppColors.skyBlue,
                    ),
                    const SizedBox(width: AppConstants.spaceXs + 2),
                    Text(
                      AppStrings.readyBadge,
                      style: textTheme.labelMedium?.copyWith(
                        color: AppColors.white,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppConstants.spaceLg),
              Text(
                AppStrings.heroTitle,
                style: (isCompact
                        ? textTheme.headlineMedium
                        : textTheme.displaySmall)
                    ?.copyWith(color: AppColors.white),
              ),
              const SizedBox(height: AppConstants.spaceSm),
              Text(
                AppStrings.heroSubtitle,
                style: textTheme.bodyLarge?.copyWith(
                  color: AppColors.iceBlue,
                ),
              ),
            ],
          );

          final iconBadge = Container(
            width: isCompact ? 56 : 76,
            height: isCompact ? 56 : 76,
            decoration: BoxDecoration(
              color: AppColors.white.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(AppConstants.radiusLg),
              border: Border.all(
                color: AppColors.skyBlue.withValues(alpha: 0.4),
              ),
            ),
            child: Icon(
              Icons.volunteer_activism_rounded,
              size: isCompact ? 28 : 38,
              color: AppColors.white,
            ),
          );

          return Padding(
            padding: EdgeInsets.all(padding),
            child: isCompact
                ? Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      iconBadge,
                      const SizedBox(height: AppConstants.spaceLg),
                      content,
                    ],
                  )
                : Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(child: content),
                      const SizedBox(width: AppConstants.spaceXxl),
                      iconBadge,
                    ],
                  ),
          );
        },
      ),
    );
  }
}

class _FeatureCardGrid extends StatelessWidget {
  const _FeatureCardGrid();

  static const _items = <_FeatureItem>[
    _FeatureItem(
      icon: Icons.inventory_rounded,
      title: AppStrings.featureShareTitle,
      description: AppStrings.featureShareDesc,
    ),
    _FeatureItem(
      icon: Icons.handshake_rounded,
      title: AppStrings.featureTrackTitle,
      description: AppStrings.featureTrackDesc,
    ),
    _FeatureItem(
      icon: Icons.analytics_rounded,
      title: AppStrings.featureInventoryTitle,
      description: AppStrings.featureInventoryDesc,
    ),
    _FeatureItem(
      icon: Icons.devices_rounded,
      title: AppStrings.featureResponsiveTitle,
      description: AppStrings.featureResponsiveDesc,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns = width >= AppConstants.compactBreakpoint ? 2 : 1;
        const spacing = AppConstants.spaceMd;

        if (columns == 1) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < _items.length; i++) ...[
                AppInfoCard(
                  icon: _items[i].icon,
                  title: _items[i].title,
                  description: _items[i].description,
                ),
                if (i < _items.length - 1) const SizedBox(height: spacing),
              ],
            ],
          );
        }

        final itemWidth = (width - spacing) / columns;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final item in _items)
              SizedBox(
                width: itemWidth,
                child: AppInfoCard(
                  icon: item.icon,
                  title: item.title,
                  description: item.description,
                ),
              ),
          ],
        );
      },
    );
  }
}

class _FeatureItem {
  const _FeatureItem({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;
}
