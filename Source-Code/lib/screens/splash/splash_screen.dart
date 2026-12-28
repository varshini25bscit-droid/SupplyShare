import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../../constants/app_constants.dart';
import '../../constants/app_strings.dart';
import '../../theme/app_colors.dart';
import '../../widgets/common/supply_share_logo.dart';
import '../onboarding/onboarding_screen.dart';

/// Animated splash screen displaying the supplyshare logo, name, tagline,
/// and a smooth loading transition into [OnboardingScreen].
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _logoScale;
  late final Animation<double> _logoFade;
  late final Animation<double> _textFade;
  late final Animation<Offset> _textSlide;
  late final Animation<double> _progressAnimation;
  Timer? _navigationTimer;

  @override
  void initState() {
    super.initState();

    _controller = AnimationController(
      vsync: this,
      duration: AppConstants.splashAnimationDuration,
    );

    _logoScale = Tween<double>(begin: 0.72, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.65, curve: Curves.easeOutBack),
      ),
    );

    _logoFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.0, 0.45, curve: Curves.easeOut),
      ),
    );

    _textFade = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.35, 0.85, curve: Curves.easeOut),
      ),
    );

    _textSlide = Tween<Offset>(
      begin: const Offset(0, 0.22),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.35, 0.9, curve: Curves.easeOutCubic),
      ),
    );

    _progressAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _controller,
        curve: const Interval(0.15, 1.0, curve: Curves.easeInOut),
      ),
    );

    _controller.forward();

    _navigationTimer = Timer(
      AppConstants.splashDuration,
      _navigateToOnboarding,
    );
  }

  void _navigateToOnboarding() {
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: AppConstants.routeTransitionDuration,
        pageBuilder: (_, _, _) => const OnboardingScreen(),
        transitionsBuilder: (_, animation, _, child) {
          final curved = CurvedAnimation(
            parent: animation,
            curve: Curves.easeOutCubic,
          );
          return FadeTransition(
            opacity: curved,
            child: SlideTransition(
              position: Tween<Offset>(
                begin: const Offset(0, 0.04),
                end: Offset.zero,
              ).animate(curved),
              child: child,
            ),
          );
        },
      ),
    );
  }

  @override
  void dispose() {
    _navigationTimer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: DecoratedBox(
        decoration: BoxDecoration(
          gradient: isDark ? AppColors.heroGradientDark : AppColors.heroGradient,
        ),
        child: SafeArea(
          child: Stack(
            children: [
              // Decorative soft light-blue glow circles
              Positioned(
                top: -80,
                right: -60,
                child: _GlowCircle(
                  diameter: 220,
                  color: AppColors.skyBlue.withValues(alpha: 0.14),
                ),
              ),
              Positioned(
                bottom: -100,
                left: -70,
                child: _GlowCircle(
                  diameter: 260,
                  color: AppColors.lightBlue.withValues(alpha: 0.12),
                ),
              ),
              // Centered brand lockup + smooth loading transition
              Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppConstants.spaceXxl,
                    vertical: AppConstants.spaceXl,
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      FadeTransition(
                        opacity: _logoFade,
                        child: ScaleTransition(
                          scale: _logoScale,
                          child: const SupplyShareLogo(
                            size: AppConstants.splashLogoSize,
                            onDarkBackground: true,
                          ),
                        ),
                      ),
                      const SizedBox(height: AppConstants.spaceXxl),
                      SlideTransition(
                        position: _textSlide,
                        child: FadeTransition(
                          opacity: _textFade,
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                AppConstants.appName,
                                style: textTheme.displaySmall?.copyWith(
                                  color: AppColors.white,
                                  letterSpacing: 0.4,
                                ),
                                textAlign: TextAlign.center,
                              ),
                              const SizedBox(height: AppConstants.spaceSm),
                              Text(
                                AppStrings.appTagline,
                                style: textTheme.bodyLarge?.copyWith(
                                  color: AppColors.iceBlue,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: AppConstants.spaceXxxl + 8),
                      FadeTransition(
                        opacity: _textFade,
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 220),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(
                                  AppConstants.radiusPill,
                                ),
                                child: AnimatedBuilder(
                                  animation: _progressAnimation,
                                  builder: (context, _) {
                                    return LinearProgressIndicator(
                                      value: _progressAnimation.value,
                                      minHeight: 6,
                                      backgroundColor:
                                          AppColors.white.withValues(alpha: 0.2),
                                      valueColor:
                                          const AlwaysStoppedAnimation<Color>(
                                        AppColors.skyBlue,
                                      ),
                                    );
                                  },
                                ),
                              ),
                              const SizedBox(height: AppConstants.spaceMd),
                              Text(
                                AppStrings.loadingLabel,
                                style: textTheme.labelMedium?.copyWith(
                                  color:
                                      AppColors.iceBlue.withValues(alpha: 0.9),
                                  fontWeight: FontWeight.w500,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ],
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

class _GlowCircle extends StatelessWidget {
  const _GlowCircle({
    required this.diameter,
    required this.color,
  });

  final double diameter;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: diameter,
        height: diameter,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: color,
        ),
      ),
    );
  }
}
