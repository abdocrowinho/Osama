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
        color: context.palette.surface,
        padding: EdgeInsets.symmetric(vertical: Layout.sectionSpacing(context)),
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
              const SizedBox(height: 26),
              BlocBuilder<WorksCubit, WorksState>(
                builder: (context, state) =>
                    WorkCollage(items: state.works),
              ),
              const SizedBox(height: 34),
              Reveal(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'من تفاصيل الخامة إلى الصورة الأخيرة',
                      style: AppText.label(color: context.palette.muted),
                    ),
                    const SizedBox(height: 14),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 920),
                      child: AspectRatio(
                        aspectRatio: 16 / 9,
                        child: const LoopVideo(
                          asset: Assets.showcaseVideo,
                          poster: Assets.showcasePoster,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
}
