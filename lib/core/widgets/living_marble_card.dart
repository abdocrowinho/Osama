import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:osama_marble/app/theme/app_palette.dart';
import 'package:osama_marble/core/responsive/layout.dart';

/// A reusable, slowly animated marble surface for editorial content.
class LivingMarbleCard extends StatefulWidget {
  const LivingMarbleCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(22),
    this.borderRadius = 20,
    this.maxTilt = 0.035,
    this.semanticLabel,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final double maxTilt;
  final String? semanticLabel;

  @override
  State<LivingMarbleCard> createState() => _LivingMarbleCardState();
}

class _LivingMarbleCardState extends State<LivingMarbleCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _motion;
  Offset _pointer = Offset.zero;
  bool _hovered = false;

  @override
  void initState() {
    super.initState();
    _motion = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 12),
    )..repeat();
  }

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  void _onHover(PointerEvent event, BoxConstraints constraints) {
    final size = constraints.biggest;
    if (size.isEmpty) return;
    setState(() {
      _hovered = true;
      _pointer = Offset(
        ((event.localPosition.dx / size.width) - .5) * 2,
        ((event.localPosition.dy / size.height) - .5) * 2,
      );
    });
  }

  void _resetPointer() {
    setState(() {
      _hovered = false;
      _pointer = Offset.zero;
    });
  }

  @override
  Widget build(BuildContext context) {
    final dark = context.palette.isDark;
    final reduceMotion = Layout.reduceMotion(context);

    return LayoutBuilder(
      builder: (context, constraints) => MouseRegion(
        onHover: reduceMotion ? null : (event) => _onHover(event, constraints),
        onExit: (_) => _resetPointer(),
        child: AnimatedBuilder(
          animation: _motion,
          builder: (context, child) {
            final t = reduceMotion ? 0.0 : _motion.value * math.pi * 2;
            final idleX = math.sin(t) * .006;
            final idleY = math.cos(t * .72) * .006;
            final tiltX = reduceMotion
                ? 0.0
                : (-_pointer.dy * widget.maxTilt) + idleX;
            final tiltY = reduceMotion
                ? 0.0
                : (_pointer.dx * widget.maxTilt) + idleY;
            final floatY = reduceMotion ? 0.0 : math.sin(t) * 1.8;

            return Transform(
              alignment: Alignment.center,
              transform: Matrix4.identity()
                ..setEntry(3, 2, 0.0015)
                ..rotateX(tiltX)
                ..rotateY(tiltY)
                ..translate(0.0, floatY),
              child: AnimatedContainer(
                duration: const Duration(milliseconds: 650),
                curve: Curves.easeOutCubic,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(widget.borderRadius),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: dark ? .24 : .10),
                      blurRadius: _hovered ? 34 : 22,
                      offset: Offset(0, _hovered ? 18 : 12),
                    ),
                    if (!dark)
                      BoxShadow(
                        color: const Color(0xFFB9B4A8)
                            .withValues(alpha: _hovered ? .18 : .10),
                        blurRadius: 24,
                        offset: const Offset(-5, -4),
                      ),
                  ],
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(widget.borderRadius),
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: CustomPaint(
                          painter: _MarbleSurfacePainter(
                            dark: dark,
                            phase: t,
                            hovered: _hovered,
                            pointer: _pointer,
                          ),
                        ),
                      ),
                      Positioned.fill(
                        child: IgnorePointer(
                          child: DecoratedBox(
                            decoration: BoxDecoration(
                              border: Border.all(
                                color: dark
                                    ? Colors.white.withValues(alpha: .13)
                                    : const Color(0xFF817B70)
                                        .withValues(alpha: .18),
                              ),
                              borderRadius:
                                  BorderRadius.circular(widget.borderRadius),
                              gradient: LinearGradient(
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                                colors: [
                                  Colors.white.withValues(
                                      alpha: dark ? .09 : .35),
                                  Colors.transparent,
                                  Colors.black.withValues(
                                      alpha: dark ? .10 : .025),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: widget.padding,
                        child: child!,
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
          child: widget.child,
        ),
      ),
    );
  }
}

class _MarbleSurfacePainter extends CustomPainter {
  const _MarbleSurfacePainter({
    required this.dark,
    required this.phase,
    required this.hovered,
    required this.pointer,
  });

  final bool dark;
  final double phase;
  final bool hovered;
  final Offset pointer;

  @override
  void paint(Canvas canvas, Size size) {
    final bounds = Offset.zero & size;
    final rect = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: dark
            ? const [
                Color(0xFF090D0C),
                Color(0xFF202725),
                Color(0xFF0D1211),
                Color(0xFF171D1B),
              ]
            : const [
                Color(0xFFF8F7F2),
                Color(0xFFE9E6DE),
                Color(0xFFFFFEFA),
                Color(0xFFE4E1D9),
              ],
        stops: const [0, .34, .68, 1],
      ).createShader(bounds);
    canvas.drawRect(bounds, rect);

    final washCenter = Offset(
      size.width * (.22 + .10 * math.sin(phase)),
      size.height * (.18 + .08 * math.cos(phase * .8)),
    );
    final wash = Paint()
      ..shader = RadialGradient(
        colors: dark
            ? [
                const Color(0xFFB6C4BC).withValues(alpha: .16),
                Colors.transparent,
              ]
            : [
                const Color(0xFFFFFFFF).withValues(alpha: .82),
                Colors.transparent,
              ],
      ).createShader(Rect.fromCircle(
        center: washCenter,
        radius: size.longestSide * .78,
      ));
    canvas.drawRect(bounds, wash);

    // Fine, irregular mineral veins.
    final veinPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = dark ? 1.15 : 1.0
      ..color = dark
          ? const Color(0xFFC4D0C8).withValues(alpha: .16)
          : const Color(0xFF8F8B82).withValues(alpha: .22);

    for (var i = 0; i < 5; i++) {
      final path = Path();
      final startY = size.height * (.12 + i * .19);
      path.moveTo(-size.width * .08, startY);
      for (var step = 0; step <= 24; step++) {
        final x = size.width * step / 24;
        final drift = math.sin(step * .47 + i * 1.7 + phase * .32) *
            (dark ? 8 : 11);
        final secondary =
            math.sin(step * .19 + i * 2.1) * (dark ? 4 : 6);
        path.lineTo(
          x,
          startY + drift + secondary + (x / size.width) * (i - 2) * 5,
        );
      }
      canvas.drawPath(path, veinPaint);
    }

    // A slow moving specular band gives the surface a living polish.
    final shineX = size.width * (.15 + .7 * ((phase / (math.pi * 2)) % 1));
    final shine = Paint()
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [
          Colors.transparent,
          Colors.white.withValues(alpha: dark ? .035 : .20),
          Colors.white.withValues(alpha: dark ? .10 : .42),
          Colors.transparent,
        ],
        stops: const [0, .38, .52, 1],
      ).createShader(Rect.fromLTWH(
        shineX - size.width * .35,
        0,
        size.width * .7,
        size.height,
      ));
    canvas.save();
    canvas.rotate(-.18);
    canvas.drawRect(
      Rect.fromLTWH(-size.width, -size.height, size.width * 3, size.height * 3),
      shine,
    );
    canvas.restore();

    if (hovered) {
      final glow = Paint()
        ..shader = RadialGradient(
          colors: [
            Colors.white.withValues(alpha: dark ? .11 : .28),
            Colors.transparent,
          ],
        ).createShader(Rect.fromCircle(
          center: Offset(
            size.width * (.5 + pointer.dx * .32),
            size.height * (.5 + pointer.dy * .32),
          ),
          radius: size.shortestSide * .85,
        ));
      canvas.drawRect(bounds, glow);
    }
  }

  @override
  bool shouldRepaint(covariant _MarbleSurfacePainter oldDelegate) =>
      oldDelegate.dark != dark ||
      oldDelegate.phase != phase ||
      oldDelegate.hovered != hovered ||
      oldDelegate.pointer != pointer;
}
