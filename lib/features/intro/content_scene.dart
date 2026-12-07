import 'package:flutter/material.dart';
import 'package:osama_marble/app/theme/app_text.dart';
import 'package:osama_marble/core/responsive/layout.dart';
import 'package:osama_marble/features/intro/intro_math.dart';
import 'package:osama_marble/features/intro/intro_scenes.dart';

class ContentScene extends StatelessWidget {
  const ContentScene({
    super.key,
    required this.scene,
    required this.index,
    required this.progress,
    required this.size,
    required this.reduceMotion,
  });

  final IntroSceneData scene;
  final int index;
  final double progress;
  final Size size;
  final bool reduceMotion;

  @override
  Widget build(BuildContext context) {
    final mobile = Layout.isMobile(context);
    final phase = reduceMotion
        ? const IntroPhase(enter: 1, exit: 0)
        : IntroPhase.fromProgress(progress);
    final isMachine = index == 3;
    final marbleLeft = index.isOdd || index == 2;
    final direction = marbleLeft ? -1.0 : 1.0;
    final imageHeight = isMachine
        ? size.height * (mobile ? .52 : 1.1)
        : size.height * (mobile ? .46 : .74);
    final imageWidth = isMachine
        ? size.width * .78
        : imageHeight * .75;
    final dx = direction *
        ((1 - phase.enter) + phase.exit) *
        size.width *
        1.1;
    final rotation = direction *
        ((1 - phase.enter) * 10 + phase.exit * 10) *
        mathPiOver180;
    final textWidth = mobile ? size.width * .86 : (size.width * .44).clamp(0.0, 560.0).toDouble();

    if (isMachine) return _finishingScene(mobile, phase);

    return Stack(children: [
      if (mobile)
        _mobileImage(imageHeight, imageWidth, phase, rotation, false)
      else
        _desktopImage(imageHeight, imageWidth, dx, rotation, false),
      _copy(mobile, textWidth, phase),
    ]);
  }

  Widget _finishingScene(bool mobile, IntroPhase phase) {
    final sweep = clamp01((progress - .25) / .5);
    final titleSize = mobile ? 32.0 : 48.0;
    final descriptionSize = mobile ? 14.0 : 17.0;
    final machineWidth = size.width * (mobile ? .86 : .42);
    final machineHeight = size.height * (mobile ? .40 : .76);
    final machineLeft = mobile
        ? (size.width - machineWidth) / 2
        : size.width * .28 - machineWidth / 2;
    final machineTop = mobile ? size.height * .035 : (size.height - machineHeight) / 2;
    final machineShift = reduceMotion ? 0.0 : (sweep - .5) * machineWidth * .3;
    final phaseShift = ((1 - phase.enter) + phase.exit) * size.width * 1.1;
    final rotation = reduceMotion
        ? 0.0
        : ((1 - phase.enter) * 8 + phase.exit * 8) * mathPiOver180;

    final machine = Opacity(
      opacity: phase.opacity,
      child: Transform.translate(
        offset: Offset(-phaseShift + machineShift, 0),
        child: Transform.rotate(
          angle: rotation,
          child: Image.asset(
            scene.image,
            fit: BoxFit.contain,
            width: machineWidth,
            height: machineHeight,
          ),
        ),
      ),
    );

    if (mobile) {
      return Stack(
        children: [
          Positioned(
            left: machineLeft,
            top: machineTop,
            width: machineWidth,
            height: machineHeight,
            child: machine,
          ),
          Positioned.fill(
            top: size.height * .45,
            child: Align(
              alignment: Alignment.center,
              child: Opacity(
                opacity: phase.opacity,
                child: Transform.translate(
                  offset: Offset(0, (1 - phase.enter) * 30 - phase.exit * 30),
                  child: SizedBox(
                    width: size.width * .86,
                    child: _copyContent(true, titleSize, descriptionSize),
                  ),
                ),
              ),
            ),
          ),
        ],
      );
    }

    final copyWidth = (size.width * .44).clamp(0.0, 560.0).toDouble();
    return Stack(
      children: [
        Positioned(
          left: machineLeft,
          top: machineTop,
          width: machineWidth,
          height: machineHeight,
          child: machine,
        ),
        Positioned.fill(
          child: Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: EdgeInsets.only(right: size.width * .06),
              child: Opacity(
                opacity: phase.opacity,
                child: Transform.translate(
                  offset: Offset(
                    (1 - phase.enter) * 40 - phase.exit * 40,
                    0,
                  ),
                  child: SizedBox(
                    width: copyWidth,
                    child: _copyContent(false, titleSize, descriptionSize),
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _desktopImage(
    double height,
    double width,
    double dx,
    double rotation,
    bool isMachine,
  ) {
    final marbleLeft = index.isOdd || index == 2;
    final side = marbleLeft ? 0.06 * size.width : null;
    final right = marbleLeft ? null : 0.06 * size.width;
    final sweep = clamp01((progress - .25) / .5);
    final machineShift = reduceMotion ? 0.0 : (sweep - .5) * width * .3;
    return Positioned(
      left: side,
      right: right,
      top: (size.height - height) / 2,
      width: width,
      height: height,
      child: Stack(clipBehavior: Clip.none, children: [
        Transform.translate(
          offset: Offset(dx + (isMachine ? machineShift : 0), 0),
          child: Transform.rotate(
            angle: rotation,
            child: _marbleImage(height, isMachine),
          ),
        ),
        if (scene.secondaryImage != null && !mobile)
          Positioned(
            left: width * .56,
            top: height * .2,
            width: width * .56,
            height: height * .56,
            child: Transform.rotate(
              angle: -5 * mathPiOver180,
              child: Transform.translate(
                offset: Offset(-dx, 0),
                child: Image.asset(scene.secondaryImage!, fit: BoxFit.contain),
              ),
            ),
          ),
      ]),
    );
  }

  Widget _mobileImage(
    double height,
    double width,
    IntroPhase phase,
    double rotation,
    bool isMachine,
  ) {
    final sweep = clamp01((progress - .25) / .5);
    final machineShift = reduceMotion ? 0.0 : (sweep - .5) * width * .3;
    return Positioned(
      top: size.height * .08,
      left: (size.width - width) / 2,
      width: width,
      height: height,
      child: Stack(clipBehavior: Clip.none, children: [
        Transform.translate(
          offset: Offset(
            (index.isOdd ? -1 : 1) * ((1 - phase.enter) + phase.exit) *
                size.width * 1.1 + (isMachine ? machineShift : 0),
            0,
          ),
          child: Transform.rotate(
            angle: rotation,
            child: _marbleImage(height, isMachine),
          ),
        ),
        if (scene.secondaryImage != null)
          Positioned(
            left: width * .56,
            top: height * .2,
            width: width * .6,
            height: height * .6,
            child: Transform.translate(
              offset: Offset(size.width * ((1 - phase.enter) + phase.exit), 0),
              child: Image.asset(scene.secondaryImage!, fit: BoxFit.contain),
            ),
          ),
      ]),
    );
  }

  Widget _marbleImage(double height, bool isMachine) {
    final image = Image.asset(scene.image, fit: BoxFit.contain);
    if (isMachine) return image;
    return Container(
      decoration: const BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: Color(0x99000000),
            blurRadius: 50,
            offset: Offset(0, 30),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(10),
        child: SizedBox(height: height, child: image),
      ),
    );
  }

  Widget _copy(bool mobile, double width, IntroPhase phase) {
    final marbleLeft = index.isOdd || index == 2;
    final alignment = mobile
        ? Alignment.bottomCenter
        : (marbleLeft ? Alignment.centerRight : Alignment.centerLeft);
    final dy = mobile
        ? 0.0
        : (1 - phase.enter) * 60 - phase.exit * 60;
    final titleSize = mobile ? 38.0 : 84.0;
    final descriptionSize = mobile ? 15.0 : 22.0;

    return Align(
      alignment: alignment,
      child: Padding(
        padding: EdgeInsets.only(
          left: mobile ? 0 : (marbleLeft ? 0 : size.width * .06),
          right: mobile ? 0 : (marbleLeft ? size.width * .06 : 0),
          bottom: mobile ? size.height * .09 : 0,
        ),
        child: Transform.translate(
          offset: Offset(0, mobile ? 0 : dy),
          child: Opacity(
            opacity: phase.opacity,
            child: SizedBox(
              width: width,
              child: _copyContent(mobile, titleSize, descriptionSize),
            ),
          ),
        ),
      ),
    );
  }


  Widget _copyContent(bool mobile, double titleSize, double descriptionSize) =>
      Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment:
            mobile ? CrossAxisAlignment.center : CrossAxisAlignment.start,
        children: [
          Text(
            scene.tag,
            textAlign: mobile ? TextAlign.center : TextAlign.start,
            style: const TextStyle(
              color: introGold,
              fontFamily: 'Plex',
              fontSize: 11,
              letterSpacing: 4,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 18),
          _title(titleSize, mobile),
          const SizedBox(height: 14),
          Text(
            scene.description,
            textAlign: mobile ? TextAlign.center : TextAlign.start,
            style: AppText.body(
              descriptionSize,
              color: introText.withValues(alpha: .8),
            ),
          ),
          if (scene.quote != null) ...[
            const SizedBox(height: 22),
            _quote(mobile),
          ],
        ],
      );

  Widget _title(double size, bool mobile) => RichText(
        textAlign: mobile ? TextAlign.center : TextAlign.start,
        textDirection: TextDirection.rtl,
        text: TextSpan(
          style: AppText.display(size, color: introText),
          children: [
            TextSpan(text: scene.title),
            if (scene.highlight != null)
              TextSpan(
                text: scene.highlight,
                style: AppText.display(size, color: introGold),
              ),
          ],
        ),
      );

  Widget _quote(bool mobile) => Container(
        padding: const EdgeInsetsDirectional.only(start: 16),
        decoration: const BoxDecoration(
          border: BorderDirectional(
            start: BorderSide(color: introGold, width: 2),
          ),
        ),
        child: Text(
          scene.quote!,
          textAlign: mobile ? TextAlign.center : TextAlign.start,
          style: AppText.display(mobile ? 16 : 22, color: introGold),
        ),
      );
}

const double mathPiOver180 = 0.017453292519943295;
