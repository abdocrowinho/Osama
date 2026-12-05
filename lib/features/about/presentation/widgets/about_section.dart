// About: the owner's own words, written on a sheet of paper in a ruqaa hand,
// then the England trip as a timeline note (placeholder until details arrive).
import 'package:flutter/material.dart';
import 'package:osama_marble/app/theme/app_palette.dart';
import 'package:osama_marble/app/theme/app_text.dart';
import 'package:osama_marble/core/constants/assets.dart';
import 'package:osama_marble/core/constants/placeholders.dart';
import 'package:osama_marble/core/responsive/layout.dart';
import 'package:osama_marble/core/widgets/animated_count.dart';
import 'package:osama_marble/core/widgets/lazy_photo.dart';
import 'package:osama_marble/core/widgets/parallax.dart';
import 'package:osama_marble/core/widgets/reveal.dart';
import 'package:osama_marble/core/widgets/section_heading.dart';
import 'package:osama_marble/features/about/presentation/widgets/notebook_sheet.dart';

class AboutSection extends StatelessWidget {
  const AboutSection({super.key});

  @override
  Widget build(BuildContext context) {
    final mobile = Layout.isMobile(context);
    final text = _AboutText();
    final photo = Reveal(child: _AboutPhoto());
    return Container(
      color: context.palette.background,
      padding: EdgeInsets.symmetric(vertical: Layout.sectionSpacing(context)),
      child: PageWidth(
        child: mobile
            ? Column(children: [text, const SizedBox(height: 48), photo])
            : Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(flex: 5, child: text),
                  const SizedBox(width: 96),
                  Expanded(flex: 5, child: photo),
                ],
              ),
      ),
    );
  }
}

class _AboutText extends StatelessWidget {
  static const _paragraphs = [
    'أنا أسامة غريب، من مواليد السيدة عائشة سنة ١٩٦٦. بدأت العمل في الرخام وعمري ١٢ سنة، ولم أترك المهنة منذ ذلك الحين.',
    'بعد ٤٦ سنة، أعمل في كل خدمات الرخام: التوريد والتركيب والتشطيب والاستشارات.',
    'وفي كل عناصر المكان: الحوائط والأرضيات والسلالم والمطابخ والدفايات والشلالات.',
  ];

  @override
  Widget build(BuildContext context) {
    final size = Layout.isMobile(context) ? 19.0 : 21.0;
    final pitch = MediaQuery.textScalerOf(context).scale(size * 2);
    const ink = Color(0xFF2A2825);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Reveal(
          child: SectionHeading(
            number: '٠١',
            label: 'من نحن',
            title: 'خبرة تُبنى حجرًا بعد حجر',
          ),
        ),
        const SizedBox(height: 36),
        Reveal(
          delay: const Duration(milliseconds: 120),
          child: NotebookSheet(
            child: RuledBlock(
              pitch: pitch,
              color: const Color(0x306B5F45),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (var i = 0; i < _paragraphs.length; i++) ...[
                    if (i > 0) SizedBox(height: pitch),
                    i == 1
                        ? _YearsParagraph(size: size, ink: ink)
                        : Text(_paragraphs[i],
                            style: AppText.hand(size, color: ink)),
                  ],
                ],
              ),
            ),
          ),
        ),
        const SizedBox(height: 44),
        const Reveal(
          delay: Duration(milliseconds: 550),
          child: _TimelineNote(),
        ),
      ],
    );
  }
}

class _YearsParagraph extends StatelessWidget {
  const _YearsParagraph({required this.size, required this.ink});

  final double size;
  final Color ink;

  @override
  Widget build(BuildContext context) => Text.rich(
    TextSpan(
      style: AppText.hand(size, color: ink),
      children: [
        const TextSpan(text: 'بعد '),
        WidgetSpan(
          alignment: PlaceholderAlignment.baseline,
          baseline: TextBaseline.alphabetic,
          child: AnimatedCount(value: 46, style: AppText.hand(size, color: ink)),
        ),
        const TextSpan(
          text: ' سنة، أعمل في كل خدمات الرخام: التوريد والتركيب والتشطيب والاستشارات.',
        ),
      ],
    ),
  );
}

class _AboutPhoto extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Parallax(
    factor: 0.05,
    child: AspectRatio(
      aspectRatio: 4 / 5,
      child: LazyPhoto(asset: Assets.work(15)),
    ),
  );
}

class _TimelineNote extends StatelessWidget {
  const _TimelineNote();

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsetsDirectional.only(start: 22),
    decoration: BoxDecoration(
      border: BorderDirectional(
        start: BorderSide(color: context.palette.brass, width: 1),
      ),
    ),
    child: const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _TimelineTitle(),
        SizedBox(height: 10),
        _PlaceholderNote(label: 'نص مؤقت', text: Placeholders.englandTrip),
      ],
    ),
  );
}

class _TimelineTitle extends StatelessWidget {
  const _TimelineTitle();

  @override
  Widget build(BuildContext context) =>
      Text('رحلة إنجلترا', style: AppText.display(28));
}

class _PlaceholderNote extends StatelessWidget {
  const _PlaceholderNote({required this.label, required this.text});
  final String label;
  final String text;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    color: context.palette.soft.withValues(alpha: 0.35),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppText.label(color: context.palette.brass)),
        const SizedBox(height: 6),
        Text(text, style: AppText.body(16, color: context.palette.muted)),
      ],
    ),
  );
}
