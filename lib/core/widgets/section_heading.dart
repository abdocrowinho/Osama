// Numbered editorial heading shared by the main sections.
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
          const SizedBox(width: 16),
          Container(width: 48, height: 1, color: palette.brass),
          const SizedBox(width: 16),
          Text(label, style: AppText.label(color: labelColor)),
        ]),
        const SizedBox(height: 18),
        ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 900),
          child: Text(
            title,
            style: AppText.display(
              Layout.isMobile(context) ? 36 : 66,
              color: titleColor,
            ),
          ),
        ),
      ],
    );
  }
}
