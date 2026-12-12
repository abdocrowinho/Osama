import 'package:flutter/widgets.dart';

abstract final class Layout {
  static const double mobileBreakpoint = 860;
  static const double largePhoneBreakpoint = 420;
  static const double desktopGridBreakpoint = 1200;
  static const double maxContentWidth = 1240;

  static bool isMobile(BuildContext context) =>
      MediaQuery.sizeOf(context).width < mobileBreakpoint;

  static double horizontalPadding(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    if (width < 560) return 20;
    if (width < mobileBreakpoint) return 32;
    return 56;
  }

  static double sectionSpacing(BuildContext context) =>
      isMobile(context) ? 58 : 82;

  static bool reduceMotion(BuildContext context) =>
      MediaQuery.disableAnimationsOf(context);
}

class PageWidth extends StatelessWidget {
  const PageWidth({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: Layout.maxContentWidth),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: Layout.horizontalPadding(context),
            ),
            child: child,
          ),
        ),
      );
}
