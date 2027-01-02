import 'package:flutter/material.dart';
import 'package:osama_marble/app/theme/app_palette.dart';
import 'package:osama_marble/app/theme/app_text.dart';

class IntroIndicators extends StatefulWidget {
  const IntroIndicators({super.key, required this.index, required this.target, required this.busy, required this.size});
  final int index, target;
  final bool busy;
  final Size size;

  @override
  State<IntroIndicators> createState() => _IntroIndicatorsState();
}

class _IntroIndicatorsState extends State<IntroIndicators> with SingleTickerProviderStateMixin {
  late final AnimationController _hint = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 900),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _hint.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mobile = widget.size.width < 860;
    final active = widget.busy ? widget.target.clamp(0, 7) : widget.index;
    return Stack(children: [
      Positioned(
        left: mobile ? 8 : 22,
        top: widget.size.height / 2 - 116,
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          for (var i = 0; i < 8; i++)
            AnimatedContainer(
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeInOut,
              width: 3,
              height: i == active ? 34 : 18,
              margin: const EdgeInsets.symmetric(vertical: 5),
              decoration: BoxDecoration(
                color: i == active ? context.palette.textPrimary : context.palette.muted.withValues(alpha: .42),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
        ]),
      ),
      if (widget.index == 0 && !widget.busy)
        Positioned(
          bottom: widget.size.height * .12,
          left: 0,
          right: 0,
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text('SCROLL', style: AppText.label(color: context.palette.muted)),
            const SizedBox(height: 12),
            RepaintBoundary(
              child: SizedBox(
                height: 30,
                child: Align(
                  alignment: Alignment.topCenter,
                  child: AnimatedBuilder(
                    animation: _hint,
                    builder: (context, _) => Container(
                      width: 1,
                      height: 30 * _hint.value,
                      color: context.palette.muted,
                    ),
                  ),
                ),
              ),
            ),
          ]),
        ),
    ]);
  }
}
