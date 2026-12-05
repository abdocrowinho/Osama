// Works: a short looping showcase, then large photos in an editorial layout.
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:osama_marble/app/theme/app_palette.dart';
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
        padding:
            EdgeInsets.symmetric(vertical: Layout.sectionSpacing(context)),
        child: PageWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Reveal(
                child: SectionHeading(
                  number: '٠٣',
                  label: 'أعمالنا',
                  title: 'أعمال خرجت من الورشة إلى البيوت',
                ),
              ),
              const SizedBox(height: 56),
              const Reveal(child: _Showcase()),
              const SizedBox(height: 72),
              const _Gallery(),
            ],
          ),
        ),
      );
}

class _Showcase extends StatelessWidget {
  const _Showcase();

  @override
  Widget build(BuildContext context) => AspectRatio(
        aspectRatio: 16 / 9,
        child: const LoopVideo(
          asset: Assets.showcaseVideo,
          poster: Assets.showcasePoster,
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
