// A sheet torn out of a yellow notebook: ragged top and bottom edges, spiral
// holes on the binding side, a margin rule and a soft shadow. No ruled lines:
// they cut through the tall ruqaa ascenders.
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:osama_marble/core/responsive/layout.dart';

class NotebookSheet extends StatelessWidget {
  const NotebookSheet({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final compact = Layout.isMobile(context);
    return Transform.rotate(
      angle: -0.008,
      child: CustomPaint(
        painter: _NotebookPainter(compact: compact),
        child: Padding(
          padding: EdgeInsets.fromLTRB(
            compact ? 26 : 34,
            compact ? 42 : 46,
            compact ? 48 : 60,
            compact ? 42 : 46,
          ),
          child: child,
        ),
      ),
    );
  }
}

class _NotebookPainter extends CustomPainter {
  const _NotebookPainter({required this.compact});

  final bool compact;

  static const double _tear = 11;
  static const double _holeRadius = 6;
  static const Color _edge = Color(0x33A08B4E);
  static const Color _margin = Color(0x2EBB5A44);

  @override
  void paint(Canvas canvas, Size size) {
    final path = _sheetPath(size);
    canvas.drawShadow(path, const Color(0x59000000), 18, false);
    canvas.drawPath(path, _fillPaint(size));
    _paintMargin(canvas, size);
    _paintHoles(canvas, size);
    canvas.drawPath(path, _edgePaint());
  }

  Paint _fillPaint(Size size) => Paint()
    ..shader = LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: const [Color(0xFFF9EEC3), Color(0xFFF0DE9F)],
    ).createShader(Offset.zero & size);

  Paint _edgePaint() => Paint()
    ..color = _edge
    ..style = PaintingStyle.stroke
    ..strokeWidth = 1.1;

  /// Rectangle with a ragged top and bottom edge, straight sides.
  Path _sheetPath(Size size) {
    final random = math.Random(19);
    final steps = (size.width / 22).round().clamp(8, 34);
    final path = Path()..moveTo(0, _tear * (0.45 + random.nextDouble() * 0.5));
    for (var i = 1; i <= steps; i++) {
      path.lineTo(size.width * i / steps, _tear * random.nextDouble());
    }
    path.lineTo(size.width, size.height - _tear * 0.5);
    for (var i = steps - 1; i >= 0; i--) {
      path.lineTo(
        size.width * i / steps,
        size.height - _tear * random.nextDouble() * 0.7,
      );
    }
    path.close();
    return path;
  }

  void _paintMargin(Canvas canvas, Size size) {
    final x = size.width - (compact ? 32 : 38);
    canvas.drawLine(
      Offset(x, 4),
      Offset(x, size.height - 4),
      Paint()
        ..color = _margin
        ..strokeWidth = 1,
    );
  }

  void _paintHoles(Canvas canvas, Size size) {
    final x = size.width - (compact ? 14 : 16);
    final hole = Paint()
      ..color = const Color(0x336B5A2E);
    final lip = Paint()
      ..color = const Color(0x40FFFFFF)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    for (var y = 46.0; y < size.height - 30; y += compact ? 62 : 66) {
      final center = Offset(x, y);
      canvas.drawCircle(center, _holeRadius, hole);
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: _holeRadius),
        math.pi * 0.15,
        math.pi * 0.7,
        false,
        lip,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _NotebookPainter oldDelegate) =>
      oldDelegate.compact != compact;
}

/// Draws faint notebook rules behind its child. The child is expected to have
/// a line height that matches [pitch], so every line of writing sits on a rule.
class RuledBlock extends StatelessWidget {
  const RuledBlock({
    super.key,
    required this.pitch,
    required this.color,
    required this.child,
  });

  final double pitch;
  final Color color;
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Positioned.fill(
        child: CustomPaint(painter: _RulePainter(pitch: pitch, color: color)),
      ),
      child,
    ],
  );
}

class _RulePainter extends CustomPainter {
  const _RulePainter({required this.pitch, required this.color});

  final double pitch;
  final Color color;

  /// Where the first baseline sits inside the first line box.
  static const double _baseline = 0.78;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1;
    for (var y = pitch * _baseline; y < size.height; y += pitch) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), paint);
    }
  }

  @override
  bool shouldRepaint(covariant _RulePainter oldDelegate) =>
      oldDelegate.pitch != pitch || oldDelegate.color != color;
}
