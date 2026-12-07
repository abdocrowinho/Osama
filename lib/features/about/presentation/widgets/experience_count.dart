import 'package:flutter/material.dart';
import 'package:osama_marble/app/theme/app_palette.dart';
import 'package:osama_marble/app/theme/app_text.dart';
import 'package:osama_marble/core/widgets/animated_count.dart';

class ExperienceCount extends StatelessWidget {
  const ExperienceCount({super.key});

  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          AnimatedCount(
            value: 46,
            style: AppText.display(58, color: context.palette.brass),
          ),
          const SizedBox(width: 12),
          Text(
            'عاماً من الخبرة\nفي صناعة الرخام',
            style: AppText.body(
              14,
              color: context.palette.muted,
              weight: FontWeight.w500,
            ),
          ),
        ],
      );
}
