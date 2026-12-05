// Breakpoints and page padding shared by every section.
import 'package:flutter/widgets.dart';

abstract final class Layout {
  static const double mobileBreakpoint = 860;
  static const double maxContentWidth = 1240;

  static bool isMobile(BuildContext context) =>
      MediaQuery.sizeOf(context).width < mobileBreakpoint;

  static double horizontalPadding(BuildContext context) =>
      isMobile(context) ? 24 : 64;

  static double sectionSpacing(BuildContext context) =>
      isMobile(context) ? 104 : 184;

  static bool reduceMotion(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context);
}

/// Centers content and caps its width on very large screens.
class PageWidth extends StatelessWidget {
  const PageWidth({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Center(
        child: ConstrainedBox(
          constraints:
              const BoxConstraints(maxWidth: Layout.maxContentWidth),
          child: Padding(
            padding: EdgeInsets.symmetric(
                horizontal: Layout.horizontalPadding(context)),
            child: child,
          ),
        ),
      );
}
