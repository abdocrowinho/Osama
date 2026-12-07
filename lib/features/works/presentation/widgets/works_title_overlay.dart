import 'package:flutter/material.dart';
import 'package:osama_marble/app/theme/app_text.dart';

class WorksTitleOverlay extends StatelessWidget {
  const WorksTitleOverlay({
    super.key,
    required this.progress,
    required this.size,
  });

  final double progress;
  final Size size;

  @override
  Widget build(BuildContext context) {
    final mobile = size.width < 860;
    final top = size.height * (.16 - .105 * progress);
    final startSize = mobile ? 31.0 : 44.0;
    final endSize = mobile ? 40.0 : 72.0;
    final titleSize = startSize + (endSize - startSize) * progress;
    final color = const Color(0xFFF3ECE1);
    return Positioned(
      top: top,
      left: 20,
      right: 20,
      child: IgnorePointer(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              progress < .5 ? '٠٣  ·  أعمالنا' : '٠٣  ·  معرض الأعمال',
              textAlign: TextAlign.center,
              style: AppText.label(color: const Color(0xFFC9A96A)).copyWith(
                shadows: _shadows,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              progress < .5 ? 'حجرٌ يترك أثره في المكان' : 'أعمالنا',
              textAlign: TextAlign.center,
              style: AppText.display(titleSize, color: color).copyWith(
                height: 1.08,
                shadows: _shadows,
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Shadow> get _shadows => const [
        Shadow(color: Color(0xAA000000), blurRadius: 18, offset: Offset(0, 3)),
        Shadow(color: Color(0x66000000), blurRadius: 4, offset: Offset(0, 1)),
      ];
}
