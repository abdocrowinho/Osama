import 'package:flutter/material.dart';
import 'package:osama_marble/app/theme/app_text.dart';
import 'package:osama_marble/features/works/presentation/widgets/works_wall_palette.dart';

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
    final titleSize = mobile ? 32.0 : 56.0;
    return Positioned(
      top: size.height * .07,
      left: 16,
      right: 16,
      child: IgnorePointer(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '٠٣  ·  أعمالنا',
              textAlign: TextAlign.center,
              style: AppText.label(color: WorksWallPalette.gold).copyWith(
                fontSize: mobile ? 11 : 13,
                shadows: _shadows,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              'حجرٌ يترك أثره في المكان',
              textAlign: TextAlign.center,
              maxLines: 1,
              softWrap: false,
              style: AppText.display(
                titleSize,
                color: WorksWallPalette.title,
              ).copyWith(height: 1.08, shadows: _shadows),
            ),
            const SizedBox(height: 8),
            Container(
              width: mobile ? 34 : 48,
              height: 2,
              decoration: BoxDecoration(
                color: WorksWallPalette.gold,
                borderRadius: BorderRadius.circular(2),
                boxShadow: const [
                  BoxShadow(color: Color(0x66C9A96A), blurRadius: 8),
                ],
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
