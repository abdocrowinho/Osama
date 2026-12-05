// Small numbered label above a large serif title, used by every section.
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
          const SizedBox(width: 14),
          Container(width: 36, height: 1, color: palette.brass),
          const SizedBox(width: 14),
          Text(label, style: AppText.label(color: labelColor)),
        ]),
        const SizedBox(height: 22),
        Text(
          title,
          style: AppText.display(Layout.isMobile(context) ? 31 : 58,
              color: titleColor),
        ),
      ],
    );
  }
}
