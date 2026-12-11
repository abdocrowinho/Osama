import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:osama_marble/app/theme/app_palette.dart';
import 'package:osama_marble/core/responsive/layout.dart';
import 'package:osama_marble/features/works/presentation/widgets/works_camera.dart';
import 'package:osama_marble/features/works/presentation/widgets/works_heading.dart';
import 'package:osama_marble/features/works/presentation/widgets/works_layout.dart';

/// The clipped image window: the world is translated and scaled inside it.
/// Shared by the pinned mobile track and the desktop in-flow stage.
class WorksCameraWindow extends StatelessWidget {
  const WorksCameraWindow({
    super.key,
    required this.viewport,
    required this.mobile,
    required this.windowHeight,
    required this.layout,
    required this.world,
    required this.cameraProgress,
  });

  final Size viewport;
  final bool mobile;
  final double windowHeight;
  final WorksLayoutResult layout;
  final Widget world;
  final ValueListenable<double> cameraProgress;

  @override
  Widget build(BuildContext context) => ClipRect(
        child: ValueListenableBuilder<double>(
          valueListenable: cameraProgress,
          child: world,
          builder: (context, value, child) => _cameraWindow(value, child!),
        ),
      );

  Widget _cameraWindow(double value, Widget child) {
    final camera = mobile
        ? mobileWorksCamera(
            progress: value,
            windowWidth: viewport.width,
            windowHeight: windowHeight,
            centers: layout.centers,
          )
        : desktopWorksCamera(
            progress: value,
            windowWidth: viewport.width,
            windowHeight: windowHeight,
            worldWidth: layout.worldWidth,
            worldHeight: layout.worldHeight,
          );
    return IgnorePointer(
      ignoring: !mobile && camera.scale <= .95,
      child: Transform.translate(
        offset: Offset(camera.translateX, camera.translateY),
        child: Transform.scale(
          alignment: Alignment.topLeft,
          scale: camera.scale,
          child: child,
        ),
      ),
    );
  }
}

class WorksStageFrame extends StatelessWidget {
  const WorksStageFrame({
    super.key,
    required this.viewport,
    required this.mobile,
    required this.windowTop,
    required this.windowHeight,
    required this.layout,
    required this.world,
    required this.cameraProgress,
    required this.trackHeight,
    required this.pinOffset,
  });

  final Size viewport;
  final bool mobile;
  final double windowTop;
  final double windowHeight;
  final WorksLayoutResult layout;
  final Widget world;
  final ValueListenable<double> cameraProgress;
  final double trackHeight;
  final ValueListenable<double> pinOffset;

  @override
  Widget build(BuildContext context) => SizedBox(
        height: trackHeight,
        child: ClipRect(
          child: ValueListenableBuilder<double>(
            valueListenable: pinOffset,
            child: SizedBox(
              height: viewport.height,
              child: ColoredBox(
                color: context.palette.surface,
                child: Stack(
                  children: [
                    Positioned(
                      top: viewport.height * .055,
                      left: Layout.horizontalPadding(context),
                      right: Layout.horizontalPadding(context),
                      child: WorksHeading(width: viewport.width),
                    ),
                    _imageWindow(),
                  ],
                ),
              ),
            ),
            builder: (context, top, child) => Transform.translate(
              offset: Offset(0, top),
              child: child,
            ),
          ),
        ),
      );

  Widget _imageWindow() => Positioned(
        top: viewport.height * windowTop,
        left: 0,
        right: 0,
        bottom: 0,
        child: WorksCameraWindow(
          viewport: viewport,
          mobile: mobile,
          windowHeight: windowHeight,
          layout: layout,
          world: world,
          cameraProgress: cameraProgress,
        ),
      );
}
