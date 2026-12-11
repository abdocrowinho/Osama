// Behind-the-scenes clips, hung under the works wall as paper prints.
// Posters only: no clip is fetched until its own play badge is pressed.
import 'package:flutter/material.dart';
import 'package:osama_marble/core/widgets/scroll_offset_scope.dart';
import 'package:osama_marble/core/network/home_request_sequence.dart';
import 'package:osama_marble/app/theme/app_palette.dart';
import 'package:osama_marble/core/responsive/layout.dart';
import 'package:osama_marble/core/widgets/reveal.dart';
import 'package:osama_marble/core/widgets/section_heading.dart';
import 'package:osama_marble/features/behind_scenes/data/repositories/clip_repository_impl.dart';
import 'package:osama_marble/features/behind_scenes/domain/entities/clip_item.dart';
import 'package:osama_marble/features/behind_scenes/presentation/widgets/clip_overlay.dart';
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
  final Map<int, GlobalKey> _cardKeys = {};
  final ClipRepositoryImpl _repository = ClipRepositoryImpl();

  /// Starts from the last known clips so the wall is never empty, then takes
  /// the cache and finally the endpoint.
  List<ClipItem> _clips = ClipRepositoryImpl.fallback();

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final cached = await _repository.cached();
      if (cached != null && mounted) {
        setState(() => _clips = cached.take(10).toList());
      }
    } catch (_) {
      // Cache is optional; the live request still needs to run in sequence.
    }
    try {
      final fresh = await HomeRequestSequence.bts(_repository.fetch);
      if (mounted) setState(() => _clips = fresh);
    } catch (error) {
      debugPrint('bts list unavailable: $error');
    }
  }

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
                  key: _cardKeys.putIfAbsent(
                    _clips[index].number,
                    () => GlobalKey(debugLabel: 'clip-card'),
                  ),
                  item: _clips[index],
                  width: tileWidth,
                  rotation: _rotation(index),
                  pinColor: workThreadColors[index % workThreadColors.length],
                  playing: _playing,
                  onPlay: (number) => _playing.value = number,
                  onOpen: (item) => _open(context, item),
                ),
              ),
            ),
          ),
      ],
    );
  }

  /// Sixteen-by-nine prints like a video shelf: five across keeps the ten in
  /// two even rows on a desktop, a phone gets two columns.
  /// A phone gets the clip on its own screen: the dialog is the only one that
  /// can exist, and it takes the sound with it when it closes.
  Future<void> _open(BuildContext context, ClipItem item) async {
    final index = _clips.indexWhere((clip) => clip.number == item.number);
    var seen = item.number;
    _playing.value = item.number;
    await showDialog<void>(
      context: context,
      barrierColor: const Color(0xF2000000),
      barrierDismissible: false,
      builder: (_) => ClipOverlay(
        items: List<ClipItem>.of(_clips),
        index: index < 0 ? 0 : index,
        onIndexChanged: (i) => seen = _clips[i].number,
      ),
    );
    _playing.value = null;
    if (!context.mounted) return;
    _comeBackTo(context, seen);
  }

  /// Closing the clip leaves the wall on the card the reader stopped on.
  void _comeBackTo(BuildContext context, int number) {
    final box = _cardKeys[number]?.currentContext?.findRenderObject();
    if (box is! RenderBox || !box.hasSize) return;
    final screen = MediaQuery.sizeOf(context);
    final top = box.localToGlobal(Offset.zero).dy;
    final bottom = top + box.size.height;
    final comfortable = screen.height * .15;
    if (top >= comfortable && bottom <= screen.height - comfortable) return;
    final documentTop = top + ScrollOffsetScope.of(context);
    ScrollOffsetScope.jump(context, documentTop - screen.height * .32);
  }

  int _columns(double width) {
    if (width < 520) return 2;
    if (width < 780) return 3;
    if (width < 1000) return 4;
    return 5;
  }

  double _rotation(int index) => index.isEven ? -2.4 : 2.4;
}
