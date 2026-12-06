import 'package:flutter/widgets.dart';
import 'package:osama_marble/app/theme/app_palette.dart';
import 'package:osama_marble/app/theme/app_text.dart';
import 'package:osama_marble/core/responsive/layout.dart';

class SectionHeading extends StatelessWidget {
  const SectionHeading({
    super.key,
    required this.number,
    required this.label,
    required this.title,
    this.dark = false,
  });

  final String number;
  final String label;
  final String title;
  final bool dark;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final titleColor = dark ? palette.onPanel : palette.textPrimary;
    final labelColor = dark ? palette.soft : palette.muted;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(mainAxisSize: MainAxisSize.min, children: [
          Text(number, style: AppText.label(color: palette.brass)),
          const SizedBox(width: 10),
          Container(width: 24, height: 1, color: palette.brass),
          const SizedBox(width: 10),
          Text(label, style: AppText.label(color: labelColor)),
        ]),
        const SizedBox(height: 12),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Text(
            title,
            style: AppText.display(
              Layout.isMobile(context) ? 31 : 44,
              color: titleColor,
            ),
          ),
        ),
      ],
    );
  }
}
