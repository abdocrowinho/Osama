// About: the owner's own words, written on a sheet of paper in a ruqaa hand,
// then the England trip as a timeline note (placeholder until details arrive).
import 'package:flutter/material.dart';
import 'package:osama_marble/app/theme/app_colors.dart';
import 'package:osama_marble/app/theme/app_text.dart';
import 'package:osama_marble/core/constants/assets.dart';
import 'package:osama_marble/core/constants/placeholders.dart';
import 'package:osama_marble/core/responsive/layout.dart';
import 'package:osama_marble/core/widgets/animated_count.dart';
import 'package:osama_marble/core/widgets/parallax.dart';
import 'package:osama_marble/core/widgets/reveal.dart';
import 'package:osama_marble/core/widgets/section_heading.dart';

class AboutSection extends StatelessWidget {
  const AboutSection({super.key});

  @override
  Widget build(BuildContext context) {
    final mobile = Layout.isMobile(context);
    final text = _AboutText();
    final photo = Reveal(child: _AboutPhoto());
    return Container(
      color: AppColors.ivory,
      padding: EdgeInsets.symmetric(vertical: Layout.sectionSpacing(context)),
      child: PageWidth(
        child: mobile
            ? Column(children: [text, const SizedBox(height: 48), photo])
            : Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(flex: 5, child: text),
                const SizedBox(width: 96),
                Expanded(flex: 5, child: photo),
              ]),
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
          child: _PaperSheet(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                for (var i = 0; i < _paragraphs.length; i++) ...[
                  if (i > 0) const SizedBox(height: 8),
                  i == 1
                      ? _YearsParagraph(size: size)
                      : Text(_paragraphs[i], style: AppText.hand(size)),
                ],
              ],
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

/// A sheet of warm paper: soft shadow, a hairline margin and faint rules.
class _PaperSheet extends StatelessWidget {
  const _PaperSheet({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Transform.rotate(
        angle: -0.008,
        child: Container(
          decoration: const BoxDecoration(
            color: Color(0xFFFBF6EA),
            boxShadow: [
              BoxShadow(
                color: Color(0x1F000000),
                blurRadius: 44,
                offset: Offset(0, 18),
              ),
              BoxShadow(
                color: Color(0x0D000000),
                blurRadius: 6,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: CustomPaint(
            painter: const _PaperPainter(),
            child: Padding(
              padding: EdgeInsets.fromLTRB(
                Layout.isMobile(context) ? 26 : 34,
                34,
                Layout.isMobile(context) ? 36 : 50,
                36,
              ),
              child: child,
            ),
          ),
        ),
      );
}

class _PaperPainter extends CustomPainter {
  const _PaperPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final rule = Paint()
      ..color = const Color(0x0D000000)
      ..strokeWidth = 1;
    for (var y = 40.0; y < size.height - 16; y += 42) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), rule);
    }
    final margin = Paint()
      ..color = const Color(0x1FB0553F)
      ..strokeWidth = 1;
    final x = size.width - 26;
    canvas.drawLine(Offset(x, 0), Offset(x, size.height), margin);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _YearsParagraph extends StatelessWidget {
  const _YearsParagraph({required this.size});

  final double size;

  @override
  Widget build(BuildContext context) => Text.rich(
        TextSpan(
          style: AppText.hand(size),
          children: [
            const TextSpan(text: 'بعد '),
            WidgetSpan(
              alignment: PlaceholderAlignment.baseline,
              baseline: TextBaseline.alphabetic,
              child: AnimatedCount(value: 46, style: AppText.hand(size)),
            ),
            const TextSpan(
                text:
                    ' سنة، أعمل في كل خدمات الرخام: التوريد والتركيب والتشطيب والاستشارات.'),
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
          child: Image.asset(Assets.work(15), fit: BoxFit.cover),
        ),
      );
}

class _TimelineNote extends StatelessWidget {
  const _TimelineNote();

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsetsDirectional.only(start: 22),
        decoration: const BoxDecoration(
          border: BorderDirectional(
            start: BorderSide(color: AppColors.brass, width: 1),
          ),
        ),
        child: const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _TimelineTitle(),
            SizedBox(height: 10),
            _PlaceholderNote(
                label: 'نص مؤقت', text: Placeholders.englandTrip),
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
        color: AppColors.beige.withValues(alpha: 0.35),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(label, style: AppText.label(color: AppColors.brass)),
            const SizedBox(height: 6),
            Text(text, style: AppText.body(16, color: AppColors.stone)),
          ],
        ),
      );
}
