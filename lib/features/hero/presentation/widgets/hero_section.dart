// Opening screen: quiet lobby video, name, one line, two buttons.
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

  /// Pulls the stone towards black galaxy in the dark theme.
  static const _nightGrade = ColorFilter.matrix(<double>[
    0.42, 0, 0, 0, 0,
    0, 0.40, 0, 0, 0,
    0, 0, 0.46, 0, 0,
    0, 0, 0, 1, 0,
  ]);

  @override
  Widget build(BuildContext context) {
    final height = MediaQuery.sizeOf(context).height.clamp(620.0, 1000.0);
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
        ColoredBox(color: dark ? const Color(0xC4050507) : const Color(0x59000000)),
        if (dark)
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  context.palette.brass.withValues(alpha: 0.10),
                  Colors.transparent,
                  context.palette.brass.withValues(alpha: 0.05),
                ],
              ),
            ),
          ),
        const Positioned.fill(child: LightSweep()),
        Align(
          alignment: AlignmentDirectional.bottomStart,
          child: PageWidth(child: _HeroText(bottomPadding: height * 0.13)),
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
          const SizedBox(height: 26),
          MaskedReveal(
            delay: const Duration(milliseconds: 150),
            child: Text('الرخام… تفصيلة تصنع المكان',
                style: AppText.display(mobile ? 46 : 88,
                    color: AppColors.ivory)),
          ),
          const SizedBox(height: 22),
          Reveal(
            delay: const Duration(milliseconds: 550),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 560),
              child: Text(
                'توريد وتركيب وتشطيب الرخام بعناية من أول اختيار الحجر حتى اللمسة الأخيرة.',
                style: AppText.body(mobile ? 16 : 19, color: AppColors.beige),
              ),
            ),
          ),
          const SizedBox(height: 36),
          const Reveal(
              delay: Duration(milliseconds: 850), child: _HeroButtons()),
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
          Container(width: 44, height: 1, color: context.palette.brass),
          const SizedBox(width: 14),
          Text('أسامة غريب',
              style: AppText.display(26, color: AppColors.beige)),
        ],
      );
}

class _HeroButtons extends StatelessWidget {
  const _HeroButtons();

  @override
  Widget build(BuildContext context) => Wrap(
        spacing: 16,
        runSpacing: 16,
        children: [
          ActionButton(
            label: 'شاهد أعمالنا',
            style: ActionButtonStyle.solidLight,
            onTap: () => context
                .read<ShellCubit>()
                .onIntent(const SectionRequested(SiteSection.works)),
          ),
          ActionButton(
            label: 'تواصل عبر واتساب',
            style: ActionButtonStyle.outlineLight,
            onTap: () => context
                .read<ContactCubit>()
                .onIntent(const ChannelPressed(ContactChannel.whatsapp)),
          ),
        ],
      );
}
