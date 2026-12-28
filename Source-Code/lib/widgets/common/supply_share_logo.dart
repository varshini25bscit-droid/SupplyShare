import 'package:material_ui/material_ui.dart';

import '../../constants/app_constants.dart';
import '../../theme/app_colors.dart';

/// Vector-styled supply sharing logo badge built with Material icons.
class SupplyShareLogo extends StatelessWidget {
  const SupplyShareLogo({
    super.key,
    this.size = AppConstants.splashLogoSize,
    this.onDarkBackground = false,
  });

  final double size;
  final bool onDarkBackground;

  @override
  Widget build(BuildContext context) {
    final radius = size * 0.28;
    final boxIconSize = size * 0.44;
    final shareBadgeSize = size * 0.34;

    return Semantics(
      label: 'SupplyShare logo',
      image: true,
      child: Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: onDarkBackground
            ? LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  AppColors.white.withValues(alpha: 0.22),
                  AppColors.lightBlue.withValues(alpha: 0.28),
                ],
              )
            : AppColors.heroGradient,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: onDarkBackground
              ? AppColors.skyBlue.withValues(alpha: 0.65)
              : AppColors.lightBlue.withValues(alpha: 0.35),
          width: 2,
        ),
        boxShadow: [
          BoxShadow(
            color: (onDarkBackground ? AppColors.skyBlue : AppColors.navy)
                .withValues(alpha: onDarkBackground ? 0.28 : 0.2),
            blurRadius: size * 0.24,
            offset: Offset(0, size * 0.08),
          ),
        ],
      ),
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Subtle inner ring accent
          Container(
            width: size * 0.78,
            height: size * 0.78,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(radius * 0.78),
              border: Border.all(
                color: AppColors.white.withValues(alpha: 0.16),
              ),
            ),
          ),
          // Core supply box icon
          Positioned(
            top: size * 0.18,
            child: Icon(
              Icons.inventory_2_rounded,
              size: boxIconSize,
              color: AppColors.white,
            ),
          ),
          // Sharing / exchange badge
          Positioned(
            right: size * 0.11,
            bottom: size * 0.11,
            child: Container(
              width: shareBadgeSize,
              height: shareBadgeSize,
              decoration: BoxDecoration(
                color: AppColors.lightBlue,
                shape: BoxShape.circle,
                border: Border.all(
                  color: onDarkBackground ? AppColors.navy : AppColors.white,
                  width: 2.5,
                ),
              ),
              child: Icon(
                Icons.swap_horiz_rounded,
                size: shareBadgeSize * 0.6,
                color: AppColors.white,
              ),
            ),
          ),
        ],
      ),
    ),
    );
  }
}
