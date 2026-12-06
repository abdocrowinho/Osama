// Cinematic opening: full-bleed stone imagery with an editorial title lockup.
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:osama_marble/app/theme/app_colors.dart';
import 'package:osama_marble/app/theme/app_palette.dart';
import 'package:osama_marble/app/theme/app_text.dart';
import 'package:osama_marble/core/constants/assets.dart';
import 'package:osama_marble/core/model/site_section.dart';
import 'package:osama_marble/core/responsive/layout.dart';
import 'package:osama_marble/core/widgets/action_button.dart';
import 'package:osama_marble/core/widgets/loop_video.dart';
import 'package:osama_marble/core/widgets/motion.dart';
import 'package:osama_marble/core/widgets/reveal.dart';
import 'package:osama_marble/features/contact/presentation/cubit/contact_cubit.dart';
import 'package:osama_marble/features/contact/presentation/intent/contact_intent.dart';
import 'package:osama_marble/features/shell/presentation/cubit/shell_cubit.dart';
import 'package:osama_marble/features/shell/presentation/intent/shell_intent.dart';

class HeroSection extends StatelessWidget {
  const HeroSection({super.key});

  static const _nightGrade = ColorFilter.matrix(<double>[
    0.42, 0, 0, 0, 0,
    0, 0.40, 0, 0, 0,
    0, 0, 0.46, 0, 0,
    0, 0, 0, 1, 0,
  ]);

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height.clamp(680.0, 1040.0);
    final dark = context.palette.isDark;
    const video = LoopVideo(asset: Assets.heroVideo, poster: Assets.heroPoster);
    return SizedBox(
      height: height,
      child: Stack(fit: StackFit.expand, children: [
        SlowZoom(
          child: dark
              ? const ColorFiltered(colorFilter: _nightGrade, child: video)
              : video,
        ),
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Colors.black.withValues(alpha: 0.26),
                Colors.black.withValues(alpha: 0.10),
                Colors.black.withValues(alpha: 0.76),
              ],
              stops: const [0, 0.34, 1],
            ),
          ),
        ),
        if (dark)
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  context.palette.brass.withValues(alpha: 0.10),
                  Colors.transparent,
                  Colors.black.withValues(alpha: 0.20),
                ],
              ),
            ),
          ),
        const Positioned.fill(child: LightSweep()),
        Align(
          alignment: AlignmentDirectional.bottomStart,
          child: PageWidth(child: _HeroText(bottomPadding: height * 0.105)),
        ),
        PositionedDirectional(
          end: Layout.horizontalPadding(context),
          bottom: 38,
          child: _VerticalIndex(color: AppColors.beige),
        ),
      ]),
    );
  }
}

class _HeroText extends StatelessWidget {
  const _HeroText({required this.bottomPadding});
  final double bottomPadding;

  @override
  Widget build(BuildContext context) {
    final mobile = Layout.isMobile(context);
    return Padding(
      padding: EdgeInsets.only(bottom: bottomPadding),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Reveal(child: _Signature()),
          const SizedBox(height: 24),
          MaskedReveal(
            delay: const Duration(milliseconds: 150),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1050),
              child: Text(
                'الرخام…\nحين تصبح التفاصيل فنّاً',
                style: AppText.display(
                  mobile ? 43 : 86,
                  color: AppColors.ivory,
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          Reveal(
            delay: const Duration(milliseconds: 420),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 570),
              child: Text(
                'نختار الحجر بعناية، ونصنع منه مساحة تحمل طابعك وتعيش معك.',
                style: AppText.body(
                  mobile ? 15 : 18,
                  color: AppColors.beige,
                ),
              ),
            ),
          ),
          const SizedBox(height: 30),
          const Reveal(
            delay: Duration(milliseconds: 650),
            child: _HeroButtons(),
          ),
        ],
      ),
    );
  }
}

class _Signature extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(width: 42, height: 1, color: context.palette.brass),
          const SizedBox(width: 14),
          Text(
            'أسامة غريب  /  أعمال الرخام',
            style: AppText.label(color: AppColors.beige),
          ),
        ],
      );
}

class _HeroButtons extends StatelessWidget {
  const _HeroButtons();

  @override
  Widget build(BuildContext context) => Wrap(
        spacing: 12,
        runSpacing: 12,
        children: [
          ActionButton(
            label: 'اكتشف أعمالنا',
            style: ActionButtonStyle.solidLight,
            onTap: () => context
                .read<ShellCubit>()
                .onIntent(const SectionRequested(SiteSection.works)),
          ),
          ActionButton(
            label: 'اطلب معاينة',
            style: ActionButtonStyle.outlineLight,
            onTap: () => context
                .read<ContactCubit>()
                .onIntent(const ChannelPressed(ContactChannel.whatsapp)),
          ),
        ],
      );
  }
}

class _VerticalIndex extends StatelessWidget {
  const _VerticalIndex({required this.color});
  final Color color;

  @override
  Widget build(BuildContext context) {
    if (Layout.isMobile(context)) return const SizedBox.shrink();
    return RotatedBox(
      quarterTurns: 1,
      child: Text(
        'EST. 1978     •     MARBLE CRAFT',
        style: AppText.label(color: color),
      ),
    );
  }
}
