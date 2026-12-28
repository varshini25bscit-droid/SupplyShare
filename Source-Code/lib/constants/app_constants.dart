/// Application-wide constants, spacing, radii, and responsive breakpoints
/// for supplyshare.
abstract final class AppConstants {
  static const String appName = 'supplyshare';

  // Spacing scale (4px base grid)
  static const double spaceXs = 4;
  static const double spaceSm = 8;
  static const double spaceMd = 12;
  static const double spaceLg = 16;
  static const double spaceXl = 20;
  static const double spaceXxl = 24;
  static const double spaceXxxl = 32;

  // Backwards-compatible aliases
  static const double defaultPadding = spaceXxl;
  static const double defaultSpacing = spaceMd;

  // Corner radii
  static const double radiusSm = 10;
  static const double radiusMd = 14;
  static const double radiusLg = 18;
  static const double radiusXl = 24;
  static const double radiusPill = 999;

  // Icon & control sizes
  static const double emptyStateIconSize = 56;
  static const double featureIconSize = 24;
  static const double iconBadgeSize = 48;
  static const double splashLogoSize = 112;
  static const double buttonMinHeight = 50;

  // Animation & transition durations
  static const Duration splashDuration = Duration(milliseconds: 2400);
  static const Duration splashAnimationDuration = Duration(milliseconds: 1100);
  static const Duration routeTransitionDuration = Duration(milliseconds: 500);
  static const Duration onboardingAnimationDuration =
      Duration(milliseconds: 320);

  // Responsive breakpoints (logical pixels)
  static const double compactBreakpoint = 520;
  static const double mediumBreakpoint = 600;
  static const double expandedBreakpoint = 840;
  static const double maxContentWidth = 960;
}
