// Contact: channel lines on one side, a short optional form on the other.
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
  Widget build(BuildContext context) {
    final mobile = Layout.isMobile(context);
    const channels = ContactChannels();
    const form = ContactFormView();
    return Container(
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
            const SizedBox(height: 56),
            if (mobile)
              const Column(children: [channels, SizedBox(height: 56), form])
            else
              const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 5, child: channels),
                  SizedBox(width: 96),
                  Expanded(flex: 5, child: form),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
