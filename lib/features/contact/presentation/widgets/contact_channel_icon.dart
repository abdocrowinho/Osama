// The small brass mark in front of every contact row.
import 'package:flutter/material.dart';
import 'package:osama_marble/app/theme/app_palette.dart';
import 'package:osama_marble/features/contact/presentation/intent/contact_intent.dart';

class ChannelIcon extends StatelessWidget {
  const ChannelIcon({super.key, required this.channel, this.size = 24, this.color});

  final ContactChannel channel;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final brass = color ?? palette.brass;
    return switch (channel) {
      ContactChannel.whatsapp => CustomPaint(
          size: Size(size, size),
          painter: _WhatsAppPainter(
            bubble: brass,
            glyph: palette.background,
          ),
        ),
      ContactChannel.call =>
        Icon(Icons.phone, size: size - 3, color: brass),
      ContactChannel.map => Icon(Icons.place, size: size, color: brass),
      ContactChannel.email =>
        Icon(Icons.mail_outline, size: size - 2, color: brass),
    };
  }
}

class _WhatsAppPainter extends CustomPainter {
  const _WhatsAppPainter({required this.bubble, required this.glyph});

  final Color bubble;
  final Color glyph;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final bubblePath = Path()
      ..addOval(Rect.fromCircle(
        center: Offset(w * 0.5, h * 0.46),
        radius: w * 0.40,
      ));
    final tail = Path()
      ..moveTo(w * 0.24, h * 0.72)
      ..lineTo(w * 0.18, h * 0.96)
      ..lineTo(w * 0.44, h * 0.80)
      ..close();
    canvas.drawPath(
      Path.combine(PathOperation.union, bubblePath, tail),
      Paint()..color = bubble,
    );
    final text = TextPainter(
      text: TextSpan(
        text: String.fromCharCode(Icons.phone.codePoint),
        style: TextStyle(
          fontSize: w * 0.42,
          fontFamily: Icons.phone.fontFamily,
          package: Icons.phone.fontPackage,
          color: glyph,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    text.paint(
      canvas,
      Offset(w * 0.5 - text.width / 2, h * 0.46 - text.height / 2),
    );
  }

  @override
  bool shouldRepaint(covariant _WhatsAppPainter oldDelegate) =>
      oldDelegate.bubble != bubble || oldDelegate.glyph != glyph;
}
