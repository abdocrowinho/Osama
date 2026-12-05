// Contact: the four ways to reach him, then a short optional form.
import 'package:flutter/material.dart';
import 'package:osama_marble/app/theme/app_palette.dart';
import 'package:osama_marble/core/responsive/layout.dart';
import 'package:osama_marble/core/widgets/reveal.dart';
import 'package:osama_marble/core/widgets/section_heading.dart';
import 'package:osama_marble/features/contact/presentation/widgets/contact_channels.dart';
import 'package:osama_marble/features/contact/presentation/widgets/contact_form_view.dart';

class ContactSection extends StatelessWidget {
  const ContactSection({super.key});

  @override
  Widget build(BuildContext context) => Container(
    color: context.palette.surface,
    padding: EdgeInsets.symmetric(vertical: Layout.sectionSpacing(context)),
    child: PageWidth(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Reveal(
            child: SectionHeading(
              number: '٠٦',
              label: 'تواصل معنا',
              title: 'خلّينا نبدأ مشروعك',
            ),
          ),
          const SizedBox(height: 52),
          const ContactChannels(),
          const ContactTail(),
          const SizedBox(height: 56),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: ConstrainedBox(
              constraints: BoxConstraints(maxWidth: 640),
              child: ContactFormView(),
            ),
          ),
        ],
      ),
    ),
  );
}
