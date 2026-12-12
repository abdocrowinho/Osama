import 'package:flutter/material.dart';
import 'package:osama_marble/core/model/site_section.dart';
import 'package:osama_marble/core/widgets/responsive_sliver_grid.dart';
import 'package:osama_marble/core/widgets/site_scaffold.dart';
import 'package:osama_marble/features/behind_scenes/data/repositories/clip_repository_impl.dart';
import 'package:osama_marble/features/behind_scenes/domain/entities/clip_item.dart';
import 'package:osama_marble/features/behind_scenes/presentation/widgets/clip_overlay.dart';
import 'package:osama_marble/features/behind_scenes/presentation/widgets/clip_polaroid.dart';
import 'package:osama_marble/features/works/presentation/widgets/works_layout.dart';

class BehindScenesFullPage extends StatelessWidget {
  const BehindScenesFullPage({super.key});

  @override
  Widget build(BuildContext context) => SiteScaffold(
        section: SiteSection.behindScenes,
        slivers: const [
          SliverToBoxAdapter(
            child: Text('كل فيديوهات خلف الكواليس',
                style: TextStyle(fontSize: 28)),
          ),
          _BehindScenesSliverGrid(),
        ],
      );
}

class _BehindScenesSliverGrid extends StatefulWidget {
  const _BehindScenesSliverGrid();

  @override
  State<_BehindScenesSliverGrid> createState() =>
      _BehindScenesSliverGridState();
}

class _BehindScenesSliverGridState extends State<_BehindScenesSliverGrid> {
  final ClipRepositoryImpl _repository = ClipRepositoryImpl();
  final ValueNotifier<int?> _playing = ValueNotifier(null);
  List<ClipItem> _clips = ClipRepositoryImpl.fallback();
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final clips = await _repository.fetch(limit: null, persistCache: false);
      if (mounted) setState(() => _clips = clips);
    } catch (error) {
      debugPrint('bts full list unavailable: $error');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    _repository.dispose();
    _playing.dispose();
    super.dispose();
  }

  Future<void> _open(ClipItem item) async {
    final index = _clips.indexWhere((clip) => clip.number == item.number);
    _playing.value = item.number;
    await showDialog<void>(
      context: context,
      barrierColor: const Color(0xF2000000),
      barrierDismissible: false,
      useSafeArea: false,
      builder: (_) => ClipOverlay(
        items: List<ClipItem>.of(_clips),
        index: index < 0 ? 0 : index,
      ),
    );
    _playing.value = null;
  }

  @override
  Widget build(BuildContext context) {
    if (_loading && _clips.isEmpty) {
      return const SliverToBoxAdapter(
        child: Padding(
          padding: EdgeInsets.all(40),
          child: Center(child: CircularProgressIndicator()),
        ),
      );
    }
    return ResponsiveSliverGrid<ClipItem>(
      items: _clips,
      childAspectRatio: 0.82,
      itemBuilder: (context, item, index) => _ClipGridCard(
        item: item,
        pinColor: workThreadColors[index % workThreadColors.length],
        playing: _playing,
        onPlay: (number) => _playing.value = number,
        onOpen: _open,
      ),
    );
  }
}

class _ClipGridCard extends StatefulWidget {
  const _ClipGridCard({
    required this.item,
    required this.pinColor,
    required this.playing,
    required this.onPlay,
    required this.onOpen,
  });

  final ClipItem item;
  final Color pinColor;
  final ValueListenable<int?> playing;
  final ValueChanged<int?> onPlay;
  final ValueChanged<ClipItem> onOpen;

  @override
  State<_ClipGridCard> createState() => _ClipGridCardState();
}

class _ClipGridCardState extends State<_ClipGridCard> {
  bool _hovered = false;

  @override
  Widget build(BuildContext context) => MouseRegion(
        onEnter: (_) => setState(() => _hovered = true),
        onExit: (_) => setState(() => _hovered = false),
        child: AnimatedScale(
          scale: _hovered ? 1.035 : 1,
          duration: const Duration(milliseconds: 180),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            decoration: BoxDecoration(
              boxShadow: _hovered
                  ? const [
                      BoxShadow(
                        color: Color(0x22000000),
                        blurRadius: 18,
                        offset: Offset(0, 8),
                      ),
                    ]
                  : const [],
            ),
            child: LayoutBuilder(
              builder: (context, box) => ClipPolaroid(
                item: widget.item,
                width: box.maxWidth,
                rotation: 0,
                pinColor: widget.pinColor,
                playing: widget.playing,
                onPlay: widget.onPlay,
                onOpen: widget.onOpen,
                hoverEnabled: false,
              ),
            ),
          ),
        ),
      );
}
