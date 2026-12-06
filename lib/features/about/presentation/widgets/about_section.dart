// About: the craft, the years behind it, and the person behind the work.
import 'package:flutter/material.dart';
import 'package:osama_marble/app/theme/app_palette.dart';
import 'package:osama_marble/app/theme/app_text.dart';
import 'package:osama_marble/core/constants/assets.dart';
import 'package:osama_marble/core/constants/placeholders.dart';
import 'package:osama_marble/core/responsive/layout.dart';
import 'package:osama_marble/core/widgets/animated_count.dart';
import 'package:osama_marble/core/widgets/lazy_photo.dart';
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
            const SizedBox(height: 42),
            if (mobile)
              const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _AboutCopy(),
                  SizedBox(height: 34),
                  _AboutImage(),
                ],
              )
            else
              const Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 6, child: _AboutCopy()),
                  SizedBox(width: 74),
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
            if (i > 0) const SizedBox(height: 20),
            Reveal(
              delay: Duration(milliseconds: 100 * i),
              child: Text(
                _paragraphs[i],
                style: AppText.body(
                  Layout.isMobile(context) ? 16 : 19,
                  color: context.palette.textSecondary,
                ),
              ),
            ),
          ],
          const SizedBox(height: 38),
          Reveal(
            delay: const Duration(milliseconds: 300),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                AnimatedCount(
                  value: 46,
                  style: AppText.display(72, color: context.palette.brass),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Text(
                    'عاماً من الخبرة\nفي صناعة الرخام',
                    style: AppText.body(
                      15,
                      color: context.palette.muted,
                      weight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 34),
          Reveal(
            delay: const Duration(milliseconds: 400),
            child: Container(
              padding: const EdgeInsetsDirectional.only(start: 18, top: 3, bottom: 3),
              decoration: BoxDecoration(
                border: BorderDirectional(
                  start: BorderSide(color: context.palette.brass, width: 2),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('رحلة إنجلترا', style: AppText.display(25)),
                  const SizedBox(height: 7),
                  Text(
                    Placeholders.englandTrip,
                    style: AppText.body(14, color: context.palette.muted),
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
        child: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            border: Border.all(
              color: context.palette.brass.withValues(alpha: 0.62),
            ),
          ),
          child: AspectRatio(
            aspectRatio: 4 / 5,
            child: Stack(
              fit: StackFit.expand,
              children: [
                const LazyPhoto(asset: Assets.work(15)),
                Align(
                  alignment: Alignment.bottomCenter,
                  child: Container(
                    height: 110,
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          Colors.black.withValues(alpha: 0.42),
                        ],
                      ),
                    ),
                  ),
                ),
                PositionedDirectional(
                  start: 22,
                  bottom: 20,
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
