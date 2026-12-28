import 'package:material_ui/material_ui.dart';

import '../../constants/app_constants.dart';
import '../../constants/app_strings.dart';
import '../../widgets/common/responsive_container.dart';
import '../../widgets/common/supply_share_logo.dart';
import '../../widgets/onboarding/onboarding_illustration.dart';
import '../home/home_screen.dart';

/// Three-screen onboarding flow explaining SupplyShare & Preparedness,
/// Responsible Supply Sharing, and Smart Assessment Features.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  static const _pages = <_OnboardingPageData>[
    _OnboardingPageData(
      illustrationType: OnboardingIllustrationType.preparedness,
      badge: AppStrings.onboardingBadge1,
      title: AppStrings.onboardingTitle1,
      description: AppStrings.onboardingDesc1,
      highlights: AppStrings.onboardingHighlights1,
    ),
    _OnboardingPageData(
      illustrationType: OnboardingIllustrationType.responsibleSharing,
      badge: AppStrings.onboardingBadge2,
      title: AppStrings.onboardingTitle2,
      description: AppStrings.onboardingDesc2,
      highlights: AppStrings.onboardingHighlights2,
    ),
    _OnboardingPageData(
      illustrationType: OnboardingIllustrationType.assessment,
      badge: AppStrings.onboardingBadge3,
      title: AppStrings.onboardingTitle3,
      description: AppStrings.onboardingDesc3,
      highlights: AppStrings.onboardingHighlights3,
    ),
  ];

  bool get _isFirstPage => _currentPage == 0;
  bool get _isLastPage => _currentPage == _pages.length - 1;

  void _goToHome() {
    Navigator.of(context).pushReplacement(
      PageRouteBuilder<void>(
        transitionDuration: AppConstants.routeTransitionDuration,
        pageBuilder: (_, _, _) => const HomeScreen(),
        transitionsBuilder: (_, animation, _, child) {
          return FadeTransition(
            opacity: CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
            ),
            child: child,
          );
        },
      ),
    );
  }

  void _handleNext() {
    if (_isLastPage) {
      _goToHome();
      return;
    }
    _pageController.nextPage(
      duration: AppConstants.onboardingAnimationDuration,
      curve: Curves.easeOutCubic,
    );
  }

  void _handleBack() {
    if (_isFirstPage) return;
    _pageController.previousPage(
      duration: AppConstants.onboardingAnimationDuration,
      curve: Curves.easeOutCubic,
    );
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: ResponsiveContainer(
        maxWidth: 640,
        child: Column(
          children: [
            // Top bar with logo lockup and Skip action
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const SupplyShareLogo(size: 36),
                      const SizedBox(width: AppConstants.spaceSm + 2),
                      Flexible(
                        child: Text(
                          AppConstants.appName,
                          style: textTheme.titleMedium,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppConstants.spaceSm),
                IgnorePointer(
                  ignoring: _isLastPage,
                  child: AnimatedOpacity(
                    opacity: _isLastPage ? 0 : 1,
                    duration: AppConstants.onboardingAnimationDuration,
                    child: TextButton(
                      onPressed: _goToHome,
                      child: const Text(AppStrings.skip),
                    ),
                  ),
                ),
              ],
            ),
            // Slides
            Expanded(
              child: PageView.builder(
                controller: _pageController,
                itemCount: _pages.length,
                onPageChanged: (index) => setState(() => _currentPage = index),
                itemBuilder: (context, index) {
                  final page = _pages[index];
                  return _OnboardingSlide(page: page);
                },
              ),
            ),
            // Indicator dots
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = 0; i < _pages.length; i++)
                  AnimatedContainer(
                    duration: AppConstants.onboardingAnimationDuration,
                    curve: Curves.easeOutCubic,
                    margin: const EdgeInsets.symmetric(
                      horizontal: AppConstants.spaceXs,
                    ),
                    width: i == _currentPage ? 28 : 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: i == _currentPage
                          ? colorScheme.secondary
                          : colorScheme.outline,
                      borderRadius: BorderRadius.circular(
                        AppConstants.radiusPill,
                      ),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: AppConstants.spaceLg),
            // Navigation buttons (Back / Next / Get Started)
            Row(
              children: [
                if (!_isFirstPage) ...[
                  OutlinedButton(
                    onPressed: _handleBack,
                    child: const Text(AppStrings.back),
                  ),
                  const SizedBox(width: AppConstants.spaceMd),
                ],
                Expanded(
                  child: ElevatedButton(
                    onPressed: _handleNext,
                    child: Text(
                      _isLastPage ? AppStrings.getStarted : AppStrings.next,
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _OnboardingSlide extends StatelessWidget {
  const _OnboardingSlide({required this.page});

  final _OnboardingPageData page;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final textTheme = Theme.of(context).textTheme;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isCompact = constraints.maxWidth < 360;
        final illustrationSize = isCompact ? 150.0 : 186.0;
        final cardPadding =
            isCompact ? AppConstants.spaceLg : AppConstants.spaceXxl;

        return Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: AppConstants.spaceMd),
            child: Card(
              child: Padding(
                padding: EdgeInsets.all(cardPadding),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    OnboardingIllustration(
                      type: page.illustrationType,
                      size: illustrationSize,
                    ),
                    const SizedBox(height: AppConstants.spaceLg),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppConstants.spaceMd,
                        vertical: AppConstants.spaceXs + 2,
                      ),
                      decoration: BoxDecoration(
                        color: colorScheme.primaryContainer,
                        borderRadius: BorderRadius.circular(
                          AppConstants.radiusPill,
                        ),
                      ),
                      child: Text(
                        page.badge,
                        style: textTheme.labelMedium?.copyWith(
                          color: colorScheme.onPrimaryContainer,
                        ),
                      ),
                    ),
                    const SizedBox(height: AppConstants.spaceMd),
                    Text(
                      page.title,
                      style: isCompact
                          ? textTheme.titleLarge
                          : textTheme.headlineSmall,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppConstants.spaceSm),
                    Text(
                      page.description,
                      style: textTheme.bodyMedium?.copyWith(
                        color: colorScheme.onSurfaceVariant,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppConstants.spaceLg),
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (var i = 0; i < page.highlights.length; i++) ...[
                          Row(
                            children: [
                              Icon(
                                Icons.check_circle_rounded,
                                size: 18,
                                color: colorScheme.secondary,
                              ),
                              const SizedBox(width: AppConstants.spaceSm),
                              Expanded(
                                child: Text(
                                  page.highlights[i],
                                  style: textTheme.bodySmall?.copyWith(
                                    color: colorScheme.onSurface,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (i < page.highlights.length - 1)
                            const SizedBox(height: AppConstants.spaceSm),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _OnboardingPageData {
  const _OnboardingPageData({
    required this.illustrationType,
    required this.badge,
    required this.title,
    required this.description,
    required this.highlights,
  });

  final OnboardingIllustrationType illustrationType;
  final String badge;
  final String title;
  final String description;
  final List<String> highlights;
}
