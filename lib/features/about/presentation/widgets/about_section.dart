import 'package:flutter/material.dart';
import 'package:visibility_detector/visibility_detector.dart';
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

  static const _aboutParagraph =
      'أنا أسامة غريب، من مواليد السيدة عائشة سنة ١٩٦٦. بدأت العمل في الرخام وعمري ١٢ سنة، ولم أترك المهنة منذ ذلك الحين.\\n\\n'
      'أعمل في كل خدمات الرخام: التوريد والتركيب والتشطيب والاستشارات، من أول اختيار الخامة حتى آخر تفصيلة في المكان.\\n\\n'
      'وفي كل عناصر المكان: الحوائط والأرضيات والسلالم والمطابخ والدفايات والشلالات.';

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _GalalaAboutCard(
            paragraph: _aboutParagraph,
          ),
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


class _GalalaAboutCard extends StatefulWidget {
  const _GalalaAboutCard({required this.paragraph});

  final String paragraph;

  @override
  State<_GalalaAboutCard> createState() => _GalalaAboutCardState();
}

class _GalalaAboutCardState extends State<_GalalaAboutCard>
    with SingleTickerProviderStateMixin {
  late final AnimationController _breathing;
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    _breathing = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 5200),
      lowerBound: 0,
      upperBound: 1,
    );
  }

  void _onVisibilityChanged(VisibilityInfo info) {
    final nextVisible = info.visibleFraction >= .14;
    if (nextVisible == _visible) return;
    setState(() => _visible = nextVisible);
    if (nextVisible && !MediaQuery.of(context).disableAnimations) {
      _breathing.repeat(reverse: true);
    } else {
      _breathing.stop();
      _breathing.value = 0;
    }
  }

  @override
  void dispose() {
    _breathing.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    return VisibilityDetector(
      key: const ValueKey('galala-about-card-visibility'),
      onVisibilityChanged: _onVisibilityChanged,
      child: AnimatedOpacity(
        opacity: _visible ? 1 : 0,
        duration: const Duration(milliseconds: 650),
        curve: Curves.easeOutCubic,
        child: AnimatedSlide(
          offset: _visible ? Offset.zero : const Offset(0, .075),
          duration: const Duration(milliseconds: 750),
          curve: Curves.easeOutCubic,
          child: AnimatedBuilder(
            animation: _breathing,
            builder: (context, child) {
              final breath = reduceMotion || !_visible
                  ? 0.0
                  : Curves.easeInOutSine.transform(_breathing.value);
              return Transform.translate(
                offset: Offset(0, -2.2 * breath),
                child: Transform.scale(
                  scale: 1 + .003 * breath,
                  child: child,
                ),
              );
            },
            child: Container(
              width: double.infinity,
              constraints: const BoxConstraints(minHeight: 285),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(
                      alpha: context.palette.isDark ? .34 : .19,
                    ),
                    blurRadius: 34,
                    spreadRadius: 1,
                    offset: const Offset(0, 19),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(22),
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: Image.asset(
                        'assets/images/glala.png',
                        fit: BoxFit.cover,
                        alignment: Alignment.center,
                      ),
                    ),
                    Positioned.fill(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            begin: Alignment.topCenter,
                            end: Alignment.bottomCenter,
                            colors: [
                              Colors.black.withValues(alpha: .58),
                              Colors.black.withValues(alpha: .28),
                              Colors.black.withValues(alpha: .66),
                            ],
                          ),
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: Layout.isMobile(context) ? 22 : 34,
                        vertical: Layout.isMobile(context) ? 26 : 34,
                      ),
                      child: Align(
                        alignment: Alignment.center,
                        child: Text(
                          widget.paragraph,
                          textDirection: TextDirection.rtl,
                          textAlign: TextAlign.right,
                          style: AppText.body(
                            Layout.isMobile(context) ? 15 : 17,
                            color: Colors.white,
                          ).copyWith(
                            height: 1.95,
                            shadows: [
                              Shadow(
                                color: Colors.black.withValues(alpha: .42),
                                blurRadius: 10,
                                offset: const Offset(0, 2),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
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
