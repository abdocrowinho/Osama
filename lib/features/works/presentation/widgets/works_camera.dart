import 'works_layout.dart';

class WorksCameraTransform {
  const WorksCameraTransform({
    required this.scale,
    required this.translateX,
    required this.translateY,
  });

  final double scale;
  final double translateX;
  final double translateY;
}

WorksCameraTransform desktopWorksCamera({
  required double progress,
  required double windowWidth,
  required double windowHeight,
  required double worldWidth,
  required double worldHeight,
}) {
  final zoom = ease(progress / .65);
  final scale = lerp(.6, 1, zoom);
  final translateX = (windowWidth - worldWidth * scale) / 2;
  final startY = (windowHeight - worldHeight * scale) / 2;
  final translateY = lerp(startY, 0, zoom) +
      ease((progress - .65) / .35) * (windowHeight - worldHeight);
  return WorksCameraTransform(
    scale: scale,
    translateX: translateX,
    translateY: translateY,
  );
}

WorksCameraTransform mobileWorksCamera({
  required double progress,
  required double windowWidth,
  required double windowHeight,
  required List<WorkPoint> centers,
}) {
  if (centers.isEmpty) {
    return const WorksCameraTransform(scale: 1, translateX: 0, translateY: 0);
  }
  if (centers.length == 1) {
    return WorksCameraTransform(
      scale: 1,
      translateX: windowWidth / 2 - centers.first.x,
      translateY: windowHeight / 2 - centers.first.y,
    );
  }
  final t = clamp01(progress / .96) * (centers.length - 1);
  final index = t.floor().clamp(0, centers.length - 2).toInt();
  final fraction = ease(t - index);
  final x = lerp(centers[index].x, centers[index + 1].x, fraction);
  final y = lerp(centers[index].y, centers[index + 1].y, fraction);
  return WorksCameraTransform(
    scale: 1,
    translateX: windowWidth / 2 - x,
    translateY: windowHeight / 2 - y,
  );
}
