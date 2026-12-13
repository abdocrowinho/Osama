import 'package:flutter/widgets.dart';
import 'package:osama_marble/core/responsive/layout.dart';

/// Holds a standalone page's heading in the same content box the home page's
/// [PageWidth] gives it.
///
/// [SiteScaffold] already pads every sliver by the page's horizontal padding,
/// while the home page adds [Layout.horizontalPadding] inside its centred
/// column. On a screen wider than [Layout.maxContentWidth] that leaves the
/// standalone heading 56 px wider on each side, so this adds exactly that
/// back and nothing on a narrower screen, where the two already agree.
class StandaloneHeadingSlot extends StatelessWidget {
  const StandaloneHeadingSlot({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    final extra = width > Layout.maxContentWidth
        ? Layout.horizontalPadding(context)
        : 0.0;
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: extra).copyWith(
        top: Layout.isMobile(context) ? 18 : 26,
        bottom: 4,
      ),
      child: child,
    );
  }
}
