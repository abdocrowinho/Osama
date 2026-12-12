// Behind-the-scenes clips use the same pinned-photo wall language as Works.
import 'package:flutter/material.dart';
import 'package:osama_marble/core/network/home_request_sequence.dart';
import 'package:osama_marble/core/constants/home_preview.dart';
import 'package:osama_marble/core/responsive/layout.dart';
import 'package:osama_marble/core/widgets/scroll_offset_scope.dart';
import 'package:osama_marble/core/widgets/section_heading.dart';
import 'package:osama_marble/app/theme/app_palette.dart';
import 'package:osama_marble/app/di/injector.dart';
import 'package:osama_marble/features/behind_scenes/domain/usecases/get_clips.dart';
import 'package:osama_marble/features/behind_scenes/domain/entities/clip_item.dart';
import 'package:osama_marble/features/behind_scenes/presentation/widgets/clip_overlay.dart';
import 'package:osama_marble/features/behind_scenes/presentation/widgets/clip_polaroid.dart';
import 'package:osama_marble/features/behind_scenes/presentation/pages/behind_scenes_full_page.dart';
import 'package:osama_marble/features/works/presentation/widgets/works_layout.dart';
import 'package:osama_marble/features/works/presentation/widgets/works_threads_painter.dart';

class BehindScenesSection extends StatefulWidget {
  const BehindScenesSection({super.key, this.fullPage = false});

  final bool fullPage;

  @override
  State<BehindScenesSection> createState() => _BehindScenesSectionState();
}

class _BehindScenesSectionState extends State<BehindScenesSection> {
  final ValueNotifier<int?> _playing = ValueNotifier(null);
  final ValueNotifier<double> _threadProgress = ValueNotifier(1);
  final Map<int, GlobalKey> _cardKeys = {};
  late final GetClips _getClips;

  List<ClipItem> _clips = const [];

  @override
  void initState() {
    super.initState();
    _getClips = serviceLocator<GetClips>();
    _clips = _getClips.fallback();
    _load();
  }

  Future<void> _load() async {
    if (widget.fullPage) {
      try {
        final fresh = await _getClips.fetch(limit: null, persistCache: false);
        if (mounted) setState(() => _clips = fresh);
      } catch (error) {
        if (mounted) debugPrint('bts full list unavailable: $error');
      }
      return;
    }
    try {
      final cached = await _getClips.cached();
      if (cached != null && mounted) setState(() => _clips = cached.take(10).toList());
    } catch (_) {
      // Cache is optional; the live request still needs to run in sequence.
    }
    try {
      final fresh = await HomeRequestSequence.bts(_repository.fetch);
      if (mounted) setState(() => _clips = fresh.take(10).toList());
    } catch (error) {
      if (mounted) debugPrint('bts list unavailable: $error');
    }
  }

  @override
  void dispose() {
    _clips = const [];
    _cardKeys.clear();
    _playing.value = null;
    _playing.dispose();
    _threadProgress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final viewport = MediaQuery.sizeOf(context);
    final mobile = Layout.isMobile(context);
    final worldHeight = mobile ? viewport.height * .75 : viewport.height * .69;
    return ColoredBox(
      color: context.palette.background,
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: Layout.sectionSpacing(context)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PageWidth(
              child: SizedBox(
                width: double.infinity,
                child: const SectionHeading(
                  number: '٠٤',
                  label: 'من قلب الشغل',
                  title: 'خلف الكواليس',
                ),
              ),
            ),
            const SizedBox(height: 28),
            LayoutBuilder(
              builder: (context, constraints) {
                final width = constraints.maxWidth;
                final visibleClips = widget.fullPage ? _clips : _clips.take(homePreviewItemCount).toList();
                final layout = mobile
                    ? mobileStaticWorksLayout(
                        count: visibleClips.length,
                        windowWidth: width,
                      )
                    : desktopWorksLayout(
                        count: visibleClips.length,
                        windowWidth: width,
                        windowHeight: worldHeight,
                      );
                return SizedBox(
                  width: width,
                  height: layout.worldHeight,
                  child: Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned.fill(
                        child: CustomPaint(
                          painter: WorksThreadsPainter(
                            layout: layout,
                            progress: _threadProgress,
                            mobile: mobile,
                          ),
                        ),
                      ),
                      ..._positionedCards(layout, mobile, visibleClips),
                    ],
                  ),
                );
              },
            ),
            if (!widget.fullPage)
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 30, 16, 12),
                child: Center(
                  child: OutlinedButton.icon(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(builder: (_) => const BehindScenesFullPage()),
                    ),
                    icon: const Icon(Icons.arrow_back, size: 17),
                    label: const Text('شاهد المزيد'),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  List<Widget> _positionedCards(WorksLayoutResult layout, bool mobile, List<ClipItem> clips) {
    final cards = <Widget>[];
    for (var index = 0; index < clips.length && index < layout.centers.length; index++) {
      final item = clips[index];
      final center = layout.centers[index];
      cards.add(
        Positioned(
          key: ValueKey(item.number),
          left: center.x - layout.cardWidth / 2,
          top: center.y - layout.cardHeight / 2,
          width: layout.cardWidth,
          child: ClipPolaroid(
            key: _cardKeys.putIfAbsent(
              item.number,
              () => GlobalKey(debugLabel: 'behind-scenes-card'),
            ),
            item: item,
            width: layout.cardWidth,
            rotation: layout.rotations[index],
            pinColor: workThreadColors[index % workThreadColors.length],
            playing: _playing,
            onPlay: (number) => _playing.value = number,
            onOpen: (clip) => _open(context, clip),
            hoverEnabled: !mobile,
          ),
        ),
      );
    }
    return cards;
  }

  Future<void> _open(BuildContext context, ClipItem item) async {
    final index = _clips.indexWhere((clip) => clip.number == item.number);
    var seen = item.number;
    _playing.value = item.number;
    await showDialog<void>(
      context: context,
      barrierColor: const Color(0xF2000000),
      barrierDismissible: false,
      useSafeArea: false,
      builder: (_) => ClipOverlay(
        items: List<ClipItem>.of(_clips),
        index: index < 0 ? 0 : index,
        onIndexChanged: (i) => seen = _clips[i].number,
      ),
    );
    _playing.value = null;
    if (!context.mounted || widget.fullPage) return;
    _comeBackTo(context, seen);
  }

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
}
