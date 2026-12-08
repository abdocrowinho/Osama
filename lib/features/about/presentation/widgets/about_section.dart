import 'package:flutter/material.dart';
import 'package:osama_marble/app/theme/app_palette.dart';
import 'package:osama_marble/core/responsive/layout.dart';
import 'package:osama_marble/core/widgets/reveal.dart';
import 'package:osama_marble/core/widgets/section_heading.dart';
import 'england_journey.dart';
import 'marble_text_card.dart';

class AboutSection extends StatelessWidget {
  const AboutSection({super.key});

  static const _aboutContent = MarbleTextContent(
    lead: 'أنا أسامة غريب، من مواليد السيدة عائشة سنة ١٩٦٦.',
    body: 'بدأت العمل في الرخام وعمري ١٢ سنة، ولم أترك المهنة منذ ذلك الحين. أعمل في كل خدمات الرخام: التوريد والتركيب والتشطيب والاستشارات، من أول اختيار الخامة حتى آخر تفصيلة في المكان.',
    closing: 'وفي كل عناصر المكان: الحوائط والأرضيات والسلالم والمطابخ والدفايات والشلالات.',
    highlight: 'الرخام',
  );

  static const _englandContent = MarbleTextContent(
    lead: 'رحلة إلى إنجلترا كانت فرصة لاكتشاف تفاصيل جديدة في عالم الحجر الطبيعي.',
    body: 'ومشاهدة كيف تلتقي الحرفة الدقيقة مع التصميم المعاصر؛ تجربة أضافت لي أفكاراً وإلهاماً أعود بهما دائماً إلى شغلي.',
    closing: 'فكل خامة لها حكاية، وكل تفصيلة تستحق أن تتعمل بإتقان.',
    highlight: 'عالم الحجر الطبيعي',
  );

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
                  number: '٠١',
                  label: 'من نحن',
                  title: 'خبرة تعرف قيمة كل حجر',
                ),
              ),
              const SizedBox(height: 28),
              const EnglandJourney(
                galalaContent: _aboutContent,
                content: _englandContent,
              ),
            ],
          ),
        ),
      );
}
