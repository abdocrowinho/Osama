// Works: a short looping showcase, then large photos in an editorial layout.
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:osama_marble/app/theme/app_colors.dart';
import 'package:osama_marble/app/theme/app_text.dart';
import 'package:osama_marble/core/constants/assets.dart';
import 'package:osama_marble/core/responsive/layout.dart';
import 'package:osama_marble/core/widgets/loop_video.dart';
import 'package:osama_marble/core/widgets/reveal.dart';
import 'package:osama_marble/core/widgets/section_heading.dart';
import 'package:osama_marble/features/works/presentation/cubit/works_cubit.dart';
import 'package:osama_marble/features/works/presentation/state/works_state.dart';
import 'package:osama_marble/features/works/presentation/widgets/work_row_view.dart';
import 'package:osama_marble/features/works/presentation/widgets/work_tile.dart';

class WorksSection extends StatelessWidget {
  const WorksSection({super.key});

  @override
  Widget build(BuildContext context) => Container(
        color: AppColors.ivory,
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
        if (Layout.isMobile(context)) {
          return Column(children: [
            for (final work in state.works)
              Padding(
                padding: const EdgeInsets.only(bottom: 40),
                child: Reveal(child: WorkTile(item: work)),
              ),
          ]);
        }
        return Column(children: [
          for (final row in state.rows)
            Padding(
              padding: const EdgeInsets.only(bottom: 72),
              child: WorkRowView(row: row),
            ),
        ]);
      });
}

/// Caption shown under each photo.
class WorkCaption extends StatelessWidget {
  const WorkCaption({super.key, required this.text});
  final String text;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(top: 12),
        child: Text(text, style: AppText.body(14, color: AppColors.stone)),
      );
}
