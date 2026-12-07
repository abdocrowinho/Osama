import 'package:flutter/material.dart';
import 'package:osama_marble/features/intro/intro_copy.dart';
import 'package:osama_marble/features/intro/intro_scenes.dart';
import 'package:osama_marble/features/intro/intro_visual.dart';

/// Service slides: image on one side, text on the other, both centered.
class ContentScene extends StatelessWidget {
  const ContentScene({
    super.key,
    required this.scene,
    required this.index,
    required this.size,
    required this.cacheWidth,
    required this.enter,
    required this.idle,
  });

  final IntroSceneData scene;
  final int index;
  final Size size;
  final int cacheWidth;
  final Animation<double> enter;
  final bool idle;

  /// The finishing machine (index 3) sits on the left, its text on the right.
  bool get _imageLeft => index.isOdd || index == 2;

  @override
  Widget build(BuildContext context) =>
      size.width < 860 ? _mobile() : _desktop();

  Widget _visual(bool mobile) => IntroVisual(
        scene: scene,
        index: index,
        size: size,
        mobile: mobile,
        cacheWidth: cacheWidth,
        enter: enter,
        idle: idle,
      );

  Widget _copy(bool mobile) => IntroCopy(
        scene: scene,
        index: index,
        mobile: mobile,
        enter: enter,
      );

  Widget _desktop() {
    final children = <Widget>[
      _visual(false),
      SizedBox(width: size.width * .07),
      SizedBox(
        width: (size.width * .36).clamp(0.0, 540.0).toDouble(),
        child: _copy(false),
      ),
    ];
    return Center(
      child: Row(
        textDirection: TextDirection.ltr,
        mainAxisSize: MainAxisSize.min,
        children: _imageLeft ? children : children.reversed.toList(),
      ),
    );
  }

  Widget _mobile() => Padding(
        padding: const EdgeInsets.fromLTRB(24, 84, 24, 32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _visual(true),
            const SizedBox(height: 20),
            Flexible(
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: SizedBox(width: size.width * .82, child: _copy(true)),
              ),
            ),
          ],
        ),
      );
}
