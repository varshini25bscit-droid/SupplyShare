import 'package:material_ui/material_ui.dart';

import '../../constants/app_constants.dart';

/// Centers page content, enforces a readable max width, and applies
/// responsive horizontal padding for different Android screen sizes.
class ResponsiveContainer extends StatelessWidget {
  const ResponsiveContainer({
    super.key,
    required this.child,
    this.maxWidth = AppConstants.maxContentWidth,
  });

  final Widget child;
  final double maxWidth;

  static double horizontalPaddingFor(double width) {
    if (width >= AppConstants.expandedBreakpoint) return AppConstants.spaceXxxl;
    if (width >= AppConstants.mediumBreakpoint) return AppConstants.spaceXxl;
    return AppConstants.spaceLg;
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: LayoutBuilder(
        builder: (context, constraints) {
          final horizontalPadding = horizontalPaddingFor(constraints.maxWidth);
          return Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: maxWidth),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: horizontalPadding,
                  vertical: AppConstants.spaceLg,
                ),
                child: child,
              ),
            ),
          );
        },
      ),
    );
  }
}
