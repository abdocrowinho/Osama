// Behind-the-scenes clips, hung under the works wall as paper prints.
// Posters only: no clip is fetched until its own play badge is pressed.
import 'package:flutter/material.dart';
import 'package:osama_marble/app/theme/app_palette.dart';
import 'package:osama_marble/core/responsive/layout.dart';
import 'package:osama_marble/core/widgets/reveal.dart';
import 'package:osama_marble/core/widgets/section_heading.dart';
import 'package:osama_marble/features/behind_scenes/data/repositories/clip_repository_impl.dart';
import 'package:osama_marble/features/behind_scenes/domain/entities/clip_item.dart';
import 'package:osama_marble/features/behind_scenes/presentation/widgets/clip_polaroid.dart';
import 'package:osama_marble/features/works/presentation/widgets/works_threads_painter.dart'
    show workThreadColors;

class BehindScenesSection extends StatefulWidget {
  const BehindScenesSection({super.key});

  @override
  State<BehindScenesSection> createState() => _BehindScenesSectionState();
}

class _BehindScenesSectionState extends State<BehindScenesSection> {
  final ValueNotifier<int?> _playing = ValueNotifier(null);
  final List<ClipItem> _clips = const ClipRepositoryImpl().load();

  @override
  void dispose() {
    _playing.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final mobile = Layout.isMobile(context);
    return ColoredBox(
      color: context.palette.surface,
      child: Padding(
        padding: EdgeInsets.only(
          top: mobile ? 10 : 6,
          bottom: Layout.sectionSpacing(context),
        ),
        child: PageWidth(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Reveal(
                child: SectionHeading(
                  number: '٠٣',
                  label: 'أعمالنا · كواليس',
                  title: 'خلف الكواليس',
                ),
              ),
              SizedBox(height: mobile ? 34 : 52),
              LayoutBuilder(
                builder: (context, constraints) => _grid(
                  context,
                  constraints.maxWidth,
                  mobile,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _grid(BuildContext context, double width, bool mobile) {
    final columns = _columns(width);
    final gap = mobile ? 12.0 : 18.0;
    final tileWidth = (width - gap * (columns - 1)) / columns;
    final cardHeight = (tileWidth - 12) * 9 / 16 + 28;
    return Wrap(
      spacing: gap,
      runSpacing: mobile ? 26 : 34,
      alignment: WrapAlignment.center,
      children: [
        for (var index = 0; index < _clips.length; index++)
          SizedBox(
            width: tileWidth,
            height: cardHeight + 18,
            child: Align(
              alignment: Alignment.topCenter,
              child: Reveal(
                delay: Duration(milliseconds: 60 * (index % columns)),
                child: ClipPolaroid(
                  key: ValueKey('clip-${_clips[index].number}'),
                  item: _clips[index],
                  width: tileWidth,
                  rotation: _rotation(index),
                  pinColor: workThreadColors[index % workThreadColors.length],
                  playing: _playing,
                  onPlay: (number) => _playing.value = number,
                ),
              ),
            ),
          ),
      ],
    );
  }

  int _columns(double width) {
    if (width < 520) return 2;
    if (width < 860) return 3;
    if (width < 1100) return 4;
    return 5;
  }

  double _rotation(int index) => index.isEven ? -2.4 : 2.4;
}
