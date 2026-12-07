import 'package:flutter/material.dart';
import 'package:osama_marble/features/intro/intro_pose.dart';

Widget composeIntroSlides({
  required Size size,
  required bool reduced,
  required bool moving,
  required bool forward,
  required int topIndex,
  required int underIndex,
  required Animation<double> animation,
  required Widget top,
  required Widget under,
  required ValueNotifier<Offset> topBgOffset,
  required ValueNotifier<Offset> underBgOffset,
  required ValueNotifier<double> openingExit,
  required ValueNotifier<double> closingProgress,
}) {
  final topLayer = _animatedSlide(
    index: topIndex,
    animation: animation,
    child: top,
    builder: (context, child) => _topTransform(
      child: child,
      size: size,
      progress: animation.value,
      reduced: reduced,
      moving: moving,
      forward: forward,
      topIndex: topIndex,
      underIndex: underIndex,
      bgOffset: topBgOffset,
      openingExit: openingExit,
      closingProgress: closingProgress,
    ),
  );
  if (!moving) return Stack(fit: StackFit.expand, children: [topLayer]);
  final underLayer = _animatedSlide(
    index: underIndex,
    animation: animation,
    child: under,
    builder: (context, child) => _underTransform(
      child: child,
      size: size,
      progress: animation.value,
      reduced: reduced,
      forward: forward,
      topIndex: topIndex,
      bgOffset: underBgOffset,
    ),
  );
  return Stack(fit: StackFit.expand, children: [underLayer, topLayer]);
}

Widget _topTransform({
  required Widget child,
  required Size size,
  required double progress,
  required bool reduced,
  required bool moving,
  required bool forward,
  required int topIndex,
  required int underIndex,
  required ValueNotifier<Offset> bgOffset,
  required ValueNotifier<double> openingExit,
  required ValueNotifier<double> closingProgress,
}) {
  if (!moving) {
    bgOffset.value = Offset.zero;
    openingExit.value = 0;
    closingProgress.value = 1;
    return child;
  }
  final p = reduced ? progress : ease(progress);
  final pose = introPose(incoming: topIndex, progress: p, size: size, forward: forward);
  bgOffset.value = reduced ? Offset.zero : pose.bgOffsetTop;
  openingExit.value = topIndex == 0 || underIndex == 0 ? p : 0;
  closingProgress.value = topIndex == 7 ? p : 1;
  if (reduced) return Opacity(opacity: p, child: child);
  return Stack(fit: StackFit.expand, children: [
    Transform(
      alignment: Alignment.center,
      transform: Matrix4.identity()
        ..setEntry(3, 2, .0006)
        ..rotateX(pose.rotateX)
        ..rotateY(pose.rotateY)
        ..translate(pose.topOffset.dx, pose.topOffset.dy),
      child: child,
    ),
    _frontEdge(introDirections[topIndex]),
  ]);
}

Widget _underTransform({
  required Widget child,
  required Size size,
  required double progress,
  required bool reduced,
  required bool forward,
  required int topIndex,
  required ValueNotifier<Offset> bgOffset,
}) {
  final p = reduced ? progress : ease(progress);
  final pose = introPose(incoming: topIndex, progress: p, size: size, forward: forward);
  bgOffset.value = reduced ? Offset.zero : pose.bgOffsetUnder;
  if (reduced) return Opacity(opacity: 1 - p, child: child);
  return Transform.translate(
    offset: pose.underOffset,
    child: Transform.scale(
      scale: pose.scale,
      child: Stack(fit: StackFit.expand, children: [
        child,
        ColoredBox(color: Colors.black.withValues(alpha: pose.shade)),
      ]),
    ),
  );
}

Widget _animatedSlide({
  required int index,
  required Animation<double> animation,
  required Widget child,
  required Widget Function(BuildContext, Widget) builder,
}) => KeyedSubtree(
  key: ValueKey('intro-slide-$index'),
  child: AnimatedBuilder(
    animation: animation,
    child: child,
    builder: (context, child) => builder(context, child!),
  ),
);

Widget _frontEdge(Offset direction) {
  const shadow = Color(0x8C000000);
  if (direction.dx > 0) return _edgeAtLeft(shadow);
  if (direction.dx < 0) return _edgeAtRight(shadow);
  if (direction.dy > 0) return _edgeAtTop(shadow);
  return _edgeAtBottom(shadow);
}

Widget _edgeAtLeft(Color color) => Positioned(
  left: 0, top: 0, bottom: 0, width: 90,
  child: DecoratedBox(decoration: BoxDecoration(
    gradient: LinearGradient(begin: Alignment.centerLeft, end: Alignment.centerRight,
      colors: [color, Colors.transparent]),
  )),
);

Widget _edgeAtRight(Color color) => Positioned(
  right: 0, top: 0, bottom: 0, width: 90,
  child: DecoratedBox(decoration: BoxDecoration(
    gradient: LinearGradient(begin: Alignment.centerRight, end: Alignment.centerLeft,
      colors: [color, Colors.transparent]),
  )),
);

Widget _edgeAtTop(Color color) => Positioned(
  left: 0, right: 0, top: 0, height: 90,
  child: DecoratedBox(decoration: BoxDecoration(
    gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter,
      colors: [color, Colors.transparent]),
  )),
);

Widget _edgeAtBottom(Color color) => Positioned(
  left: 0, right: 0, bottom: 0, height: 90,
  child: DecoratedBox(decoration: BoxDecoration(
    gradient: LinearGradient(begin: Alignment.bottomCenter, end: Alignment.topCenter,
      colors: [color, Colors.transparent]),
  )),
);
