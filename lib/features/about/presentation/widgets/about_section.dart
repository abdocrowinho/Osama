import 'dart:math' as math;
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
      'أنا أسامة غريب، من مواليد السيدة عائشة سنة ١٩٦٦. بدأت العمل في الرخام وعمري ١٢ سنة، ولم أترك المهنة منذ ذلك الحين.\n\n'
      'أعمل في كل خدمات الرخام: التوريد والتركيب والتشطيب والاستشارات، من أول اختيار الخامة حتى آخر تفصيلة في المكان.\n\n'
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
  late final AnimationController _motion;
  bool _visible = false;

  @override
  void initState() {
    super.initState();
    _motion = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1100),
    );
  }

  void _onVisibilityChanged(VisibilityInfo info) {
    final nextVisible = info.visibleFraction >= .14;
    if (nextVisible == _visible) return;
    setState(() => _visible = nextVisible);
    if (nextVisible && !MediaQuery.of(context).disableAnimations) {
      _motion.forward(from: 0);
    } else {
      _motion.reverse();
    }
  }

  @override
  void dispose() {
    _motion.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final paragraph = widget.paragraph.replaceAll(RegExp(r'\\s+'), ' ').trim();

    return VisibilityDetector(
      key: const ValueKey('galaxy-about-card-visibility'),
      onVisibilityChanged: _onVisibilityChanged,
      child: AnimatedBuilder(
        animation: _motion,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 390),
            child: SizedBox(
              height: Layout.isMobile(context) ? 500 : 520,
              width: double.infinity,
              child: Material(
                color: context.palette.surface,
                borderRadius: BorderRadius.circular(22),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // Keep the complete original marble image visible; never crop it.
                    Image.asset(
                      'assets/images/galaxy.png',
                      fit: BoxFit.contain,
                      alignment: Alignment.center,
                    ),
                    Padding(
                      padding: EdgeInsets.symmetric(
                        horizontal: Layout.isMobile(context) ? 22 : 30,
                        vertical: Layout.isMobile(context) ? 28 : 34,
                      ),
                      child: Align(
                        alignment: Alignment.center,
                        child: Stack(
                          alignment: Alignment.center,
                          children: [
                            // A light outline keeps the black lettering readable
                            // on both light and dark areas of the marble.
                            Text(
                              paragraph,
                              textDirection: TextDirection.rtl,
                              textAlign: TextAlign.right,
                              style: AppText.body(
                                Layout.isMobile(context) ? 15 : 17,
                                color: Colors.white,
                              ).copyWith(
                                height: 1.95,
                                foreground: Paint()
                                  ..style = PaintingStyle.stroke
                                  ..strokeWidth = 3.2
                                  ..color = Colors.white,
                              ),
                            ),
                            Text(
                              paragraph,
                              textDirection: TextDirection.rtl,
                              textAlign: TextAlign.right,
                              style: AppText.body(
                                Layout.isMobile(context) ? 15 : 17,
                                color: Colors.black,
                              ).copyWith(height: 1.95),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        builder: (context, card) {
          final t = reduceMotion
              ? (_visible ? 1.0 : 0.0)
              : Curves.easeOutCubic.transform(_motion.value);
          // Move and rotate the entire card as one unit.
          return Opacity(
            opacity: t,
            child: Transform.translate(
              offset: Offset(reduceMotion ? 0 : 72 * (1 - t), 0),
              child: Transform.rotate(
                alignment: Alignment.center,
                angle: 7.0 * math.pi / 180,
                child: card,
              ),
            ),
          );
        },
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
