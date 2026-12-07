import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:osama_marble/app/theme/app_palette.dart';
import 'package:osama_marble/core/responsive/layout.dart';
import 'package:osama_marble/features/works/presentation/widgets/works_camera.dart';
import 'package:osama_marble/features/works/presentation/widgets/works_heading.dart';
import 'package:osama_marble/features/works/presentation/widgets/works_layout.dart';

class WorksStageFrame extends StatelessWidget {
  const WorksStageFrame({
    super.key,
    required this.viewport,
    required this.mobile,
    required this.windowTop,
    required this.windowHeight,
    required this.layout,
    required this.world,
    required this.progress,
  });

  final Size viewport;
  final bool mobile;
  final double windowTop;
  final double windowHeight;
  final WorksLayoutResult layout;
  final Widget world;
  final ValueListenable<double> progress;

  @override
  Widget build(BuildContext context) => ClipRect(
        child: ColoredBox(
          color: context.palette.background,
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
      );

  Widget _imageWindow() => Positioned(
        top: viewport.height * windowTop,
        left: 0,
        right: 0,
        bottom: 0,
        child: ClipRect(
          child: ValueListenableBuilder<double>(
            valueListenable: progress,
            child: world,
            builder: (context, value, child) =>
                _cameraWindow(value, child!),
          ),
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
