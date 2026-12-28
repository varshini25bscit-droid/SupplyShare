import 'package:material_ui/material_ui.dart';

import '../constants/app_constants.dart';
import 'app_colors.dart';
import 'app_typography.dart';

/// Material 3 light and dark themes for supplyshare using Navy Blue,
/// Light Blue, and White.
abstract final class AppTheme {
  static ThemeData get light {
    const colorScheme = ColorScheme(
      brightness: Brightness.light,
      primary: AppColors.navy,
      onPrimary: AppColors.white,
      primaryContainer: AppColors.iceBlue,
      onPrimaryContainer: AppColors.navy,
      secondary: AppColors.lightBlue,
      onSecondary: AppColors.white,
      secondaryContainer: AppColors.iceBlueStrong,
      onSecondaryContainer: AppColors.navy,
      tertiary: AppColors.skyBlue,
      onTertiary: AppColors.navyDark,
      error: AppColors.error,
      onError: AppColors.white,
      surface: AppColors.white,
      onSurface: AppColors.textPrimaryLight,
      surfaceContainerLowest: AppColors.white,
      surfaceContainerLow: AppColors.backgroundLight,
      surfaceContainer: AppColors.surfaceVariantLight,
      surfaceContainerHigh: AppColors.iceBlue,
      surfaceContainerHighest: AppColors.iceBlueStrong,
      onSurfaceVariant: AppColors.textSecondaryLight,
      outline: AppColors.borderLight,
      outlineVariant: AppColors.surfaceVariantLight,
    );

    return _buildTheme(
      colorScheme: colorScheme,
      scaffoldBackground: AppColors.backgroundLight,
      cardColor: AppColors.white,
      cardBorder: AppColors.borderLight,
      textPrimary: AppColors.textPrimaryLight,
      textSecondary: AppColors.textSecondaryLight,
      appBarBackground: AppColors.navy,
      appBarForeground: AppColors.white,
      inputFill: AppColors.white,
    );
  }

  static ThemeData get dark {
    const colorScheme = ColorScheme(
      brightness: Brightness.dark,
      primary: AppColors.skyBlue,
      onPrimary: AppColors.navyDark,
      primaryContainer: AppColors.surfaceVariantDark,
      onPrimaryContainer: AppColors.white,
      secondary: AppColors.lightBlue,
      onSecondary: AppColors.navyDark,
      secondaryContainer: AppColors.navyMedium,
      onSecondaryContainer: AppColors.iceBlue,
      tertiary: AppColors.iceBlue,
      onTertiary: AppColors.navyDark,
      error: Color(0xFFEF5350),
      onError: AppColors.navyDark,
      surface: AppColors.surfaceDark,
      onSurface: AppColors.textPrimaryDark,
      surfaceContainerLowest: AppColors.navyDark,
      surfaceContainerLow: AppColors.surfaceDark,
      surfaceContainer: AppColors.surfaceVariantDark,
      surfaceContainerHigh: AppColors.navyMedium,
      surfaceContainerHighest: AppColors.borderDark,
      onSurfaceVariant: AppColors.textSecondaryDark,
      outline: AppColors.borderDark,
      outlineVariant: AppColors.surfaceVariantDark,
    );

    return _buildTheme(
      colorScheme: colorScheme,
      scaffoldBackground: AppColors.backgroundDark,
      cardColor: AppColors.surfaceDark,
      cardBorder: AppColors.borderDark,
      textPrimary: AppColors.textPrimaryDark,
      textSecondary: AppColors.textSecondaryDark,
      appBarBackground: AppColors.surfaceDark,
      appBarForeground: AppColors.white,
      inputFill: AppColors.surfaceVariantDark,
    );
  }

  static ThemeData _buildTheme({
    required ColorScheme colorScheme,
    required Color scaffoldBackground,
    required Color cardColor,
    required Color cardBorder,
    required Color textPrimary,
    required Color textSecondary,
    required Color appBarBackground,
    required Color appBarForeground,
    required Color inputFill,
  }) {
    final textTheme = AppTypography.buildTextTheme(
      primary: textPrimary,
      secondary: textSecondary,
    );

    final roundedCardShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppConstants.radiusLg),
      side: BorderSide(color: cardBorder),
    );

    final buttonShape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppConstants.radiusMd),
    );

    return ThemeData(
      useMaterial3: true,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: scaffoldBackground,
      textTheme: textTheme,
      appBarTheme: AppBarTheme(
        backgroundColor: appBarBackground,
        foregroundColor: appBarForeground,
        elevation: 0,
        scrolledUnderElevation: 1,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge?.copyWith(
          color: appBarForeground,
          fontWeight: FontWeight.w700,
        ),
        iconTheme: IconThemeData(color: appBarForeground),
      ),
      cardTheme: CardThemeData(
        color: cardColor,
        elevation: colorScheme.brightness == Brightness.light ? 1 : 0,
        shadowColor: AppColors.navy.withValues(alpha: 0.08),
        margin: EdgeInsets.zero,
        shape: roundedCardShape,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: colorScheme.primary,
          foregroundColor: colorScheme.onPrimary,
          minimumSize: const Size(0, AppConstants.buttonMinHeight),
          padding: const EdgeInsets.symmetric(
            horizontal: AppConstants.spaceXl,
            vertical: AppConstants.spaceMd,
          ),
          elevation: 0,
          shape: buttonShape,
          textStyle: textTheme.labelLarge,
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: colorScheme.secondary,
          foregroundColor: colorScheme.onSecondary,
          minimumSize: const Size(0, AppConstants.buttonMinHeight),
          padding: const EdgeInsets.symmetric(
            horizontal: AppConstants.spaceXl,
            vertical: AppConstants.spaceMd,
          ),
          shape: buttonShape,
          textStyle: textTheme.labelLarge,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colorScheme.primary,
          minimumSize: const Size(0, AppConstants.buttonMinHeight),
          padding: const EdgeInsets.symmetric(
            horizontal: AppConstants.spaceXl,
            vertical: AppConstants.spaceMd,
          ),
          side: BorderSide(color: colorScheme.outline, width: 1.2),
          shape: buttonShape,
          textStyle: textTheme.labelLarge,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: inputFill,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppConstants.spaceLg,
          vertical: AppConstants.spaceMd + 2,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusMd),
          borderSide: BorderSide(color: cardBorder),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusMd),
          borderSide: BorderSide(color: cardBorder),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusMd),
          borderSide: BorderSide(color: colorScheme.secondary, width: 1.8),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusMd),
          borderSide: BorderSide(color: colorScheme.error),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colorScheme.primaryContainer,
        labelStyle: textTheme.labelMedium?.copyWith(
          color: colorScheme.onPrimaryContainer,
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: AppConstants.spaceMd,
          vertical: AppConstants.spaceXs,
        ),
        side: BorderSide.none,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusPill),
        ),
      ),
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        backgroundColor: colorScheme.primary,
        foregroundColor: colorScheme.onPrimary,
        elevation: 2,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(AppConstants.radiusLg),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: cardColor,
        indicatorColor: colorScheme.primaryContainer,
        elevation: 2,
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return textTheme.labelSmall?.copyWith(
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            color: isSelected ? colorScheme.primary : textSecondary,
          );
        }),
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            color: isSelected ? colorScheme.primary : textSecondary,
          );
        }),
      ),
      dividerTheme: DividerThemeData(
        color: cardBorder,
        thickness: 1,
        space: 1,
      ),
      iconTheme: IconThemeData(color: colorScheme.primary),
    );
  }
}
