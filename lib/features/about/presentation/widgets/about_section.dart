import 'package:flutter/material.dart';
import 'package:osama_marble/app/theme/app_palette.dart';
import 'package:osama_marble/app/theme/app_text.dart';
import 'package:osama_marble/core/constants/assets.dart';
import 'package:osama_marble/core/constants/placeholders.dart';
import 'package:osama_marble/core/responsive/layout.dart';
import 'package:osama_marble/core/widgets/animated_count.dart';
import 'package:osama_marble/core/widgets/lazy_photo.dart';
import 'package:osama_marble/core/widgets/living_marble_card.dart';
import 'package:osama_marble/core/widgets/reveal.dart';
import 'package:osama_marble/core/widgets/section_heading.dart';

class AboutSection extends StatelessWidget {
  const AboutSection({super.key});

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
            if (mobile)
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _AboutCopy(),
                  SizedBox(height: 24),
                  _AboutImage(),
                ],
              )
            else
              const Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(flex: 6, child: _AboutCopy()),
                  SizedBox(width: 48),
                  Expanded(flex: 5, child: _AboutImage()),
                ],
              ),
          ],
        ),
      ),
    );
  }
}

class _AboutCopy extends StatelessWidget {
  const _AboutCopy();

  static const _paragraphs = [
    'أنا أسامة غريب، من مواليد السيدة عائشة سنة ١٩٦٦. بدأت العمل في الرخام وعمري ١٢ سنة، ولم أترك المهنة منذ ذلك الحين.',
    'أعمل في كل خدمات الرخام: التوريد والتركيب والتشطيب والاستشارات، من أول اختيار الخامة حتى آخر تفصيلة في المكان.',
    'وفي كل عناصر المكان: الحوائط والأرضيات والسلالم والمطابخ والدفايات والشلالات.',
  ];

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < _paragraphs.length; i++) ...[
            if (i > 0) const SizedBox(height: 14),
            Reveal(
              delay: Duration(milliseconds: 70 * i),
              child: LivingMarbleCard(
                padding: EdgeInsets.symmetric(
                  horizontal: Layout.isMobile(context) ? 18 : 24,
                  vertical: Layout.isMobile(context) ? 18 : 22,
                ),
                child: Text(
                  _paragraphs[i],
                  textDirection: TextDirection.rtl,
                  style: AppText.body(
                    Layout.isMobile(context) ? 15 : 17,
                    color: context.palette.textPrimary,
                  ).copyWith(height: 1.9),
                ),
              ),
            ),
          ],
          const SizedBox(height: 24),
          Reveal(
            delay: const Duration(milliseconds: 220),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                AnimatedCount(
                  value: 46,
                  style: AppText.display(58, color: context.palette.brass),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    'عاماً من الخبرة\nفي صناعة الرخام',
                    style: AppText.body(
                      14,
                      color: context.palette.muted,
                      weight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          Reveal(
            delay: const Duration(milliseconds: 280),
            child: LivingMarbleCard(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'رحلة إنجلترا',
                    textDirection: TextDirection.rtl,
                    style: AppText.display(
                      22,
                      color: context.palette.textPrimary,
                    ),
                  ),
                  const SizedBox(height: 9),
                  Text(
                    Placeholders.englandTrip,
                    textDirection: TextDirection.rtl,
                    style: AppText.body(
                      13,
                      color: context.palette.textSecondary,
                    ).copyWith(height: 1.85),
                  ),
                ],
              ),
            ),
          ),
        ],
      );
}

class _AboutImage extends StatelessWidget {
  const _AboutImage();

  @override
  Widget build(BuildContext context) => Reveal(
        child: ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: AspectRatio(
            aspectRatio: 1.24,
            child: Stack(
              fit: StackFit.expand,
              children: [
                LazyPhoto(asset: Assets.work(15)),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Container(
                    height: 78,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.38),
                        ],
                      ),
                    ),
                  ),
                ),
                PositionedDirectional(
                  start: 16,
                  bottom: 14,
                  child: Text(
                    'حرفة • دقة • ثقة',
                    style: AppText.label(color: Colors.white),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
}
