// The glyph on the outer edge of each contact row. Drawn from the bundled
// icon font plus one small custom path, so no image assets are downloaded.
import 'package:flutter/material.dart';
import 'package:osama_marble/app/theme/app_colors.dart';
import 'package:osama_marble/features/contact/presentation/intent/contact_intent.dart';

class ChannelIcon extends StatelessWidget {
  const ChannelIcon({super.key, required this.channel, this.size = 26});

  final ContactChannel channel;
  final double size;

  @override
  Widget build(BuildContext context) => switch (channel) {
    ContactChannel.whatsapp => SizedBox.square(
      dimension: size,
      child: CustomPaint(painter: const _WhatsAppPainter()),
    ),
    ContactChannel.call => Icon(
      Icons.phone,
      size: size - 3,
      color: AppColors.brass,
    ),
    ContactChannel.map => Icon(Icons.place, size: size, color: AppColors.brass),
    ContactChannel.email => Icon(
      Icons.mail,
      size: size - 2,
      color: AppColors.brass,
    ),
  };
}

/// Brass speech bubble with the handset knocked out of it.
class _WhatsAppPainter extends CustomPainter {
  const _WhatsAppPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24;
    final bubble = Path()
      ..addOval(
        Rect.fromCircle(center: Offset(12 * s, 11.6 * s), radius: 9.2 * s),
      );
    final tail = Path()
      ..moveTo(5.0 * s, 17.2 * s)
      ..lineTo(3.2 * s, 21.8 * s)
      ..lineTo(8.2 * s, 20.2 * s)
      ..close();
    canvas.drawPath(
      Path.combine(PathOperation.union, bubble, tail),
      Paint()..color = AppColors.brass,
    );
    _paintHandset(canvas, size, s);
  }

  void _paintHandset(Canvas canvas, Size size, double s) {
    final painter = TextPainter(
      text: TextSpan(
        text: String.fromCharCode(Icons.phone.codePoint),
        style: TextStyle(
          fontSize: 12.5 * s,
          fontFamily: Icons.phone.fontFamily,
          package: Icons.phone.fontPackage,
          color: AppColors.paper,
        ),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    painter.paint(
      canvas,
      Offset(
        (size.width - painter.width) / 2,
        (size.height - painter.height) / 2 - 0.6 * s,
      ),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
