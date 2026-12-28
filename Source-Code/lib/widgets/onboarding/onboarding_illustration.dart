import 'package:material_ui/material_ui.dart';

import '../../constants/app_constants.dart';
import '../../theme/app_colors.dart';

/// Identifies which onboarding illustration to render.
enum OnboardingIllustrationType {
  preparedness,
  responsibleSharing,
  assessment,
}

/// Custom vector-styled illustrations for the three supplyshare onboarding
/// screens using the navy blue, light blue, and white palette.
class OnboardingIllustration extends StatelessWidget {
  const OnboardingIllustration({
    super.key,
    required this.type,
    this.size = 180,
  });

  final OnboardingIllustrationType type;
  final double size;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final bgColor = isDark ? AppColors.surfaceVariantDark : AppColors.iceBlue;
    final ringColor = isDark
        ? AppColors.skyBlue.withValues(alpha: 0.22)
        : AppColors.lightBlue.withValues(alpha: 0.22);

    return RepaintBoundary(
      child: SizedBox(
        width: size,
        height: size * 0.84,
      child: Stack(
        alignment: Alignment.center,
        clipBehavior: Clip.none,
        children: [
          // Soft outer backdrop halo
          Container(
            width: size * 0.78,
            height: size * 0.78,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: bgColor,
              border: Border.all(color: ringColor, width: 2),
            ),
          ),
          // Accent corner dots
          Positioned(
            top: size * 0.08,
            left: size * 0.12,
            child: _AccentDot(
              size: 12,
              color: AppColors.lightBlue.withValues(alpha: 0.55),
            ),
          ),
          Positioned(
            bottom: size * 0.08,
            right: size * 0.1,
            child: _AccentDot(
              size: 16,
              color: AppColors.skyBlue.withValues(alpha: 0.45),
            ),
          ),
          // Main scene per step
          switch (type) {
            OnboardingIllustrationType.preparedness =>
              _PreparednessScene(size: size, isDark: isDark),
            OnboardingIllustrationType.responsibleSharing =>
              _ResponsibleSharingScene(size: size, isDark: isDark),
            OnboardingIllustrationType.assessment =>
              _AssessmentScene(size: size, isDark: isDark),
          },
        ],
      ),
      ),
    );
  }
}

class _PreparednessScene extends StatelessWidget {
  const _PreparednessScene({required this.size, required this.isDark});

  final double size;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final cardColor = isDark ? AppColors.surfaceDark : AppColors.white;
    final borderColor = isDark ? AppColors.borderDark : AppColors.borderLight;

    return Stack(
      alignment: Alignment.center,
      children: [
        // Central supply kit card
        Container(
          width: size * 0.52,
          height: size * 0.46,
          decoration: BoxDecoration(
            gradient: isDark ? AppColors.heroGradientDark : AppColors.heroGradient,
            borderRadius: BorderRadius.circular(AppConstants.radiusXl),
            boxShadow: [
              BoxShadow(
                color: AppColors.navy.withValues(alpha: 0.22),
                blurRadius: 16,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: const Icon(
            Icons.inventory_2_rounded,
            size: 46,
            color: AppColors.white,
          ),
        ),
        // Floating shield badge (preparedness)
        Positioned(
          top: size * 0.06,
          right: size * 0.14,
          child: _FloatingBadge(
            color: AppColors.lightBlue,
            borderColor: cardColor,
            icon: Icons.shield_rounded,
            iconColor: AppColors.white,
            size: 42,
          ),
        ),
        // Floating readiness checklist pill
        Positioned(
          bottom: size * 0.07,
          left: size * 0.1,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(AppConstants.radiusMd),
              border: Border.all(color: borderColor),
              boxShadow: [
                BoxShadow(
                  color: AppColors.navy.withValues(alpha: 0.08),
                  blurRadius: 10,
                  offset: const Offset(0, 4),
                ),
              ],
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.check_circle_rounded,
                  size: 16,
                  color: AppColors.success,
                ),
                const SizedBox(width: 6),
                Container(
                  width: 34,
                  height: 6,
                  decoration: BoxDecoration(
                    color: AppColors.lightBlue.withValues(alpha: 0.55),
                    borderRadius: BorderRadius.circular(4),
                  ),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _ResponsibleSharingScene extends StatelessWidget {
  const _ResponsibleSharingScene({required this.size, required this.isDark});

  final double size;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final cardColor = isDark ? AppColors.surfaceDark : AppColors.white;

    return Stack(
      alignment: Alignment.center,
      children: [
        // Central circle with handshake icon
        Container(
          width: size * 0.5,
          height: size * 0.5,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: isDark ? AppColors.heroGradientDark : AppColors.heroGradient,
            boxShadow: [
              BoxShadow(
                color: AppColors.navy.withValues(alpha: 0.22),
                blurRadius: 16,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: const Icon(
            Icons.handshake_rounded,
            size: 46,
            color: AppColors.white,
          ),
        ),
        // Left supply node
        Positioned(
          left: size * 0.1,
          top: size * 0.18,
          child: _FloatingBadge(
            color: cardColor,
            borderColor: AppColors.lightBlue.withValues(alpha: 0.5),
            icon: Icons.volunteer_activism_rounded,
            iconColor: AppColors.lightBlue,
            size: 40,
          ),
        ),
        // Right balance / fair-share node
        Positioned(
          right: size * 0.1,
          bottom: size * 0.14,
          child: _FloatingBadge(
            color: AppColors.lightBlue,
            borderColor: cardColor,
            icon: Icons.balance_rounded,
            iconColor: AppColors.white,
            size: 42,
          ),
        ),
        // Top verified eco/responsible badge
        Positioned(
          right: size * 0.16,
          top: size * 0.06,
          child: _FloatingBadge(
            color: AppColors.success,
            borderColor: cardColor,
            icon: Icons.verified_rounded,
            iconColor: AppColors.white,
            size: 32,
          ),
        ),
      ],
    );
  }
}

class _AssessmentScene extends StatelessWidget {
  const _AssessmentScene({required this.size, required this.isDark});

  final double size;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final cardColor = isDark ? AppColors.surfaceDark : AppColors.white;
    final borderColor = isDark ? AppColors.borderDark : AppColors.borderLight;
    final barTrack = isDark ? AppColors.navyMedium : AppColors.surfaceVariantLight;

    return Stack(
      alignment: Alignment.center,
      children: [
        // Dashboard / assessment card
        Container(
          width: size * 0.58,
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(AppConstants.radiusLg),
            border: Border.all(color: borderColor, width: 1.5),
            boxShadow: [
              BoxShadow(
                color: AppColors.navy.withValues(alpha: 0.12),
                blurRadius: 16,
                offset: const Offset(0, 8),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    width: 42,
                    height: 7,
                    decoration: BoxDecoration(
                      color: isDark ? AppColors.skyBlue : AppColors.navy,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
                  const Icon(
                    Icons.analytics_rounded,
                    size: 18,
                    color: AppColors.lightBlue,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              _MiniBar(fillFraction: 0.85, trackColor: barTrack, fillColor: AppColors.navy),
              const SizedBox(height: 8),
              _MiniBar(
                fillFraction: 0.65,
                trackColor: barTrack,
                fillColor: AppColors.lightBlue,
              ),
              const SizedBox(height: 8),
              _MiniBar(
                fillFraction: 0.45,
                trackColor: barTrack,
                fillColor: AppColors.skyBlue,
              ),
            ],
          ),
        ),
        // Floating assessment check badge
        Positioned(
          top: size * 0.05,
          right: size * 0.12,
          child: _FloatingBadge(
            color: AppColors.navy,
            borderColor: cardColor,
            icon: Icons.fact_check_rounded,
            iconColor: AppColors.skyBlue,
            size: 42,
          ),
        ),
        // Floating trend badge
        Positioned(
          bottom: size * 0.08,
          left: size * 0.11,
          child: _FloatingBadge(
            color: AppColors.lightBlue,
            borderColor: cardColor,
            icon: Icons.trending_up_rounded,
            iconColor: AppColors.white,
            size: 36,
          ),
        ),
      ],
    );
  }
}

class _FloatingBadge extends StatelessWidget {
  const _FloatingBadge({
    required this.color,
    required this.borderColor,
    required this.icon,
    required this.iconColor,
    required this.size,
  });

  final Color color;
  final Color borderColor;
  final IconData icon;
  final Color iconColor;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(size * 0.34),
        border: Border.all(color: borderColor, width: 2.5),
        boxShadow: [
          BoxShadow(
            color: AppColors.navy.withValues(alpha: 0.16),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Icon(icon, size: size * 0.52, color: iconColor),
    );
  }
}

class _MiniBar extends StatelessWidget {
  const _MiniBar({
    required this.fillFraction,
    required this.trackColor,
    required this.fillColor,
  });

  final double fillFraction;
  final Color trackColor;
  final Color fillColor;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(4),
      child: Stack(
        children: [
          Container(height: 8, width: double.infinity, color: trackColor),
          FractionallySizedBox(
            widthFactor: fillFraction,
            child: Container(height: 8, color: fillColor),
          ),
        ],
      ),
    );
  }
}

class _AccentDot extends StatelessWidget {
  const _AccentDot({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(shape: BoxShape.circle, color: color),
    );
  }
}
