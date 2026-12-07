import 'package:flutter/material.dart';
import 'package:osama_marble/app/theme/app_palette.dart';
import 'package:osama_marble/app/theme/app_text.dart';

class WorksHeading extends StatelessWidget {
  const WorksHeading({super.key, required this.width});

  final double width;

  @override
  Widget build(BuildContext context) {
    final size = (width * .054).clamp(34.0, 78.0).toDouble();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('٠٣', style: AppText.label(color: context.palette.brass)),
            const SizedBox(width: 10),
            Container(width: 24, height: 1, color: context.palette.brass),
            const SizedBox(width: 10),
            Text('أعمالنا', style: AppText.label(color: context.palette.muted)),
          ],
        ),
        const SizedBox(height: 12),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerStart,
          child: Text(
            'حجرٌ يترك أثره في المكان',
            textAlign: TextAlign.right,
            maxLines: 1,
            style: AppText.display(size, color: context.palette.textPrimary),
          ),
        ),
      ],
    );
  }
}