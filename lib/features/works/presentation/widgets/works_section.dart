// Portfolio: cinematic film frame followed by an asymmetric project gallery.
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:osama_marble/app/theme/app_palette.dart';
import 'package:osama_marble/app/theme/app_text.dart';
import 'package:osama_marble/core/constants/assets.dart';
import 'package:osama_marble/core/responsive/layout.dart';
import 'package:osama_marble/core/widgets/loop_video.dart';
import 'package:osama_marble/core/widgets/reveal.dart';
import 'package:osama_marble/core/widgets/section_heading.dart';
import 'package:osama_marble/features/works/presentation/cubit/works_cubit.dart';
import 'package:osama_marble/features/works/presentation/state/works_state.dart';
import 'package:osama_marble/features/works/presentation/widgets/work_collage.dart';

class WorksSection extends StatelessWidget {
  const WorksSection({super.key});

  @override
  Widget build(BuildContext context) => Container(
        color: context.palette.background,
        padding: EdgeInsets.symmetric(
          vertical: Layout.sectionSpacing(context),
        ),
        child: PageWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Reveal(
                child: SectionHeading(
                  number: '٠٣',
                  label: 'أعمالنا',
                  title: 'حجرٌ يترك أثره في المكان',
                ),
              ),
              const SizedBox(height: 38),
              const Reveal(child: _Showcase()),
              const SizedBox(height: 18),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'من تفاصيل الخامة إلى الصورة الأخيرة',
                    style: AppText.label(color: context.palette.muted),
                  ),
                  Text(
                    '01 — 06',
                    style: AppText.label(color: context.palette.brass),
                  ),
                ],
              ),
              const SizedBox(height: 58),
              const _Gallery(),
            ],
          ),
        ),
      );
}

class _Showcase extends StatelessWidget {
  const _Showcase();

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          border: Border.all(color: context.palette.brass.withValues(alpha: 0.55)),
        ),
        child: AspectRatio(
          aspectRatio: Layout.isMobile(context) ? 4 / 3 : 16 / 8.5,
          child: const LoopVideo(
            asset: Assets.showcaseVideo,
            poster: Assets.showcasePoster,
          ),
        ),
      );
}

class _Gallery extends StatelessWidget {
  const _Gallery();

  @override
  Widget build(BuildContext context) =>
      BlocBuilder<WorksCubit, WorksState>(builder: (context, state) {
        return WorkCollage(items: state.works);
      });
}
