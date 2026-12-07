import 'package:flutter/material.dart';
import 'package:osama_marble/app/theme/app_palette.dart';
import 'package:osama_marble/app/theme/app_text.dart';
import 'package:osama_marble/core/responsive/layout.dart';
import 'package:osama_marble/core/widgets/animated_count.dart';
import 'package:osama_marble/core/widgets/reveal.dart';
import 'package:osama_marble/core/widgets/section_heading.dart';
import 'about_cards.dart';
import 'england_journey.dart';

class AboutSection extends StatelessWidget {
  const AboutSection({super.key});

  static const _aboutParagraph =
      'أنا أسامة غريب، من مواليد السيدة عائشة سنة ١٩٦٦. بدأت العمل في الرخام وعمري ١٢ سنة، ولم أترك المهنة منذ ذلك الحين.\n\n'
      'أعمل في كل خدمات الرخام: التوريد والتركيب والتشطيب والاستشارات، من أول اختيار الخامة حتى آخر تفصيلة في المكان.\n\n'
      'وفي كل عناصر المكان: الحوائط والأرضيات والسلالم والمطابخ والدفايات والشلالات.';

  static const _englandParagraph =
      'رحلة إلى إنجلترا كانت فرصة لاكتشاف تفاصيل جديدة في عالم الحجر الطبيعي، ومشاهدة كيف تلتقي الحرفة الدقيقة مع التصميم المعاصر. تجربة أضافت لي أفكاراً وإلهاماً أعود بهما دائماً إلى شغلي؛ فكل خامة لها حكاية، وكل تفصيلة تستحق أن تتعمل بإتقان.';

  @override
  Widget build(BuildContext context) {
    final mobile = Layout.isMobile(context);
    return Container(
      color: context.palette.surface,
      padding: EdgeInsets.symmetric(vertical: Layout.sectionSpacing(context)),
      child: PageWidth(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Reveal(
              child: SectionHeading(
                number: '٠١',
                label: 'من نحن',
                title: 'خبرة تعرف قيمة كل حجر',
              ),
            ),
            const SizedBox(height: 28),
            if (mobile) _buildMobileStory(context) else _buildDesktopStory(context),
          ],
        ),
      ),
    );
  }

  Widget _buildMobileStory(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          const GalalaAboutCard(paragraph: _aboutParagraph),
          const SizedBox(height: 26),
          _ExperienceCount(),
          const SizedBox(height: 8),
          EnglandJourney(paragraph: _englandParagraph),
        ],
      );

  Widget _buildDesktopStory(BuildContext context) => Column(
        children: [
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: SizedBox(
              width: 440,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const GalalaAboutCard(paragraph: _aboutParagraph),
                  const SizedBox(height: 18),
                  _ExperienceCount(),
                ],
              ),
            ),
          ),
          EnglandJourney(paragraph: _englandParagraph),
        ],
      );
}

class _ExperienceCount extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Reveal(
        delay: const Duration(milliseconds: 220),
        child: Row(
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
        ),
      );
}
