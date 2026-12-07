import 'package:flutter/material.dart';
import 'package:osama_marble/features/intro/intro_idle_motion.dart';
import 'package:osama_marble/features/intro/intro_reveal.dart';
import 'package:osama_marble/features/intro/intro_scenes.dart';

/// The marble slab or machine. It enters before the text, each slide its way.
class IntroVisual extends StatelessWidget {
  const IntroVisual({
    super.key,
    required this.scene,
    required this.index,
    required this.size,
    required this.mobile,
    required this.cacheWidth,
    required this.enter,
    required this.idle,
  });

  final IntroSceneData scene;
  final int index, cacheWidth;
  final Size size;
  final bool mobile, idle;
  final Animation<double> enter;

  bool get _machine => index == 3;

  double get _height {
    if (mobile) return size.height * (_machine ? .26 : .34);
    if (!_machine) {
      return (size.height * .62).clamp(0.0, size.width * .4).toDouble();
    }
    return (size.height * .44).clamp(0.0, size.width * .26).toDouble();
  }

  Offset get _from => switch (index) {
        0 => Offset(size.width * .5, 0),
        1 => Offset(0, size.height * .6),
        2 => Offset(0, -size.height * .6),
        4 => Offset.zero,
        _ => Offset(-size.width * .5, 0),
      };

  @override
  Widget build(BuildContext context) {
    final height = _height;
    return IntroReveal(
      animation: enter,
      start: .25,
      span: .4,
      from: _from,
      angle: index == 0 ? .14 : (index == 5 ? -.12 : 0),
      scale: index == 4 ? .55 : 1,
      child: IntroIdleMotion(
        enabled: idle,
        machine: _machine,
        width: height,
        child: _picture(height),
      ),
    );
  }

  Widget _picture(double height) {
    if (_machine) {
      return _image(scene.image, height * .95, height, BoxFit.contain);
    }
    final width = height * (mobile ? .72 : .75);
    final second = scene.secondaryImage;
    if (second == null) return _slab(scene.image, width, height);
    return SizedBox(
      width: width * 1.35,
      height: height,
      child: Stack(
        children: [
          Positioned(left: 0, child: _slab(scene.image, width, height)),
          Positioned(
            right: 0,
            top: height * .24,
            child: IntroReveal(
              animation: enter,
              start: .32,
              from: Offset(size.width * .4, 0),
              child: _slab(second, width * .7, height * .7),
            ),
          ),
        ],
      ),
    );
  }

  Widget _slab(String asset, double width, double height) => ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: _image(asset, width, height, BoxFit.cover),
      );

  Widget _image(String asset, double width, double height, BoxFit fit) =>
      Image.asset(
        asset,
        width: width,
        height: height,
        fit: fit,
        cacheWidth: cacheWidth,
        filterQuality: FilterQuality.medium,
        gaplessPlayback: true,
      );
}
