import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:osama_marble/app/theme/app_palette.dart';
import 'package:osama_marble/app/theme/app_text.dart';
import 'package:osama_marble/core/constants/assets.dart';
import 'package:osama_marble/core/model/site_section.dart';
import 'package:osama_marble/core/responsive/layout.dart';
import 'package:osama_marble/core/widgets/reveal.dart';
import 'package:osama_marble/features/contact/presentation/cubit/contact_cubit.dart';
import 'package:osama_marble/features/contact/presentation/intent/contact_intent.dart';
import 'package:osama_marble/features/shell/presentation/cubit/shell_cubit.dart';
import 'package:osama_marble/features/shell/presentation/intent/shell_intent.dart';

class HeroSection extends StatelessWidget {
  const HeroSection({super.key});

  @override
  Widget build(BuildContext context) {
    final mobile = Layout.isMobile(context);
    return Container(
      color: context.palette.background,
      child: PageWidth(
        child: Padding(
          padding: EdgeInsets.only(
            top: mobile ? 98 : 112,
            bottom: mobile ? 44 : 58,
          ),
          child: mobile
              ? const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _HeroCopy(),
                    SizedBox(height: 26),
                    _HeroImage(),
                  ],
                )
              : ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: MediaQuery.sizeOf(context).height - 170,
                  ),
                  child: const Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Expanded(flex: 11, child: _HeroCopy()),
                      SizedBox(width: 52),
                      Expanded(flex: 9, child: _HeroImage()),
                    ],
                  ),
                ),
        ),
      ),
    );
  }
}

class _HeroCopy extends StatelessWidget {
  const _HeroCopy();

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Reveal(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: context.palette.brass,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  'خبرة في أعمال الرخام والتشطيب',
                  style: AppText.label(color: context.palette.muted),
                ),
              ],
            ),
          ),
          const SizedBox(height: 22),
          Reveal(
            delay: const Duration(milliseconds: 100),
            child: Text(
              'الرخام…\nحين تصبح التفاصيل فنّاً',
              style: AppText.display(
                Layout.isMobile(context) ? 38 : 52,
                color: context.palette.textPrimary,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Reveal(
            delay: const Duration(milliseconds: 180),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 520),
              child: Text(
                'نختار الحجر بعناية، وننفّذ كل تفصيلة لتعيش معك وتليق بمكانك.',
                style: AppText.body(
                  Layout.isMobile(context) ? 15 : 17,
                  color: context.palette.textSecondary,
                ),
              ),
            ),
          ),
          const SizedBox(height: 26),
          Reveal(
            delay: const Duration(milliseconds: 260),
            child: Wrap(
              spacing: 10,
              runSpacing: 10,
              children: [
                _MarbleHeroButton(
                  label: 'شاهد أعمالنا',
                  image: 'assets/images/webp/galaxy.webp',
                  onTap: () => context
                      .read<ShellCubit>()
                      .onIntent(const SectionRequested(SiteSection.works)),
                ),
                _MarbleHeroButton(
                  label: 'اطلب معاينة',
                  image: 'assets/images/webp/calacatta.webp',
                  onTap: () => context.read<ContactCubit>().onIntent(
                      const ChannelPressed(ContactChannel.whatsapp)),
                ),
              ],
            ),
          ),
        ],
      );
}

class _HeroImage extends StatelessWidget {
  const _HeroImage();

  @override
  Widget build(BuildContext context) => ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: AspectRatio(
          aspectRatio: Layout.isMobile(context) ? 16 / 10 : 1.12,
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.asset(Assets.heroPoster, fit: BoxFit.cover),
              DecoratedBox(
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
              PositionedDirectional(
                start: 18,
                bottom: 16,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 13, vertical: 8),
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.42),
                    borderRadius: BorderRadius.circular(7),
                  ),
                  child: Text(
                    'تفاصيل تصنع الفرق',
                    style: AppText.label(color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
}


class _MarbleHeroButton extends StatelessWidget {
  const _MarbleHeroButton({
    required this.label,
    required this.image,
    required this.onTap,
  });

  final String label;
  final String image;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final dark = context.palette.isDark;
    return Material(
      color: dark ? const Color(0xFF202629) : const Color(0xFFF8F7F4),
      borderRadius: BorderRadius.circular(9),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsetsDirectional.fromSTEB(5, 5, 14, 5),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(5),
                child: Image.asset(
                  image,
                  width: 30,
                  height: 30,
                  fit: BoxFit.cover,
                ),
              ),
              const SizedBox(width: 9),
              Text(
                label,
                style: AppText.body(
                  12,
                  color: context.palette.textPrimary,
                  weight: FontWeight.w500,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
