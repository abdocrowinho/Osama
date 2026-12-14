import 'package:flutter/material.dart';
import 'package:osama_marble/core/model/site_section.dart';
import 'package:osama_marble/core/utils/arabic_numbers.dart';
import 'package:osama_marble/core/widgets/media_grid_card.dart';
import 'package:osama_marble/core/widgets/responsive_sliver_grid.dart';
import 'package:osama_marble/core/widgets/section_heading.dart';
import 'package:osama_marble/core/widgets/site_scaffold.dart';
import 'package:osama_marble/core/widgets/standalone_heading_slot.dart';
import 'package:osama_marble/app/di/injector.dart';
import 'package:osama_marble/features/behind_scenes/domain/usecases/get_clips.dart';
import 'package:osama_marble/features/behind_scenes/domain/entities/clip_item.dart';
import 'package:osama_marble/features/behind_scenes/presentation/widgets/clip_overlay.dart';

class BehindScenesFullPage extends StatelessWidget {
  const BehindScenesFullPage({super.key});

  @override
  Widget build(BuildContext context) => SiteScaffold(
        section: SiteSection.behindScenes,
        slivers: const [
          SliverToBoxAdapter(
            child: StandaloneHeadingSlot(
              child: SizedBox(
                width: double.infinity,
                child: SectionHeading(
                  number: '٠٤',
                  label: 'من قلب الشغل',
                  title: 'خلف الكواليس',
                ),
              ),
            ),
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
  late final GetClips _getClips;
  List<ClipItem> _clips = const [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _getClips = serviceLocator<GetClips>();
    _clips = _getClips.fallback();
    _load();
  }

  Future<void> _load() async {
    try {
      final clips = await _getClips.fetch(limit: null, persistCache: false);
      if (mounted) setState(() => _clips = clips);
    } catch (error) {
      debugPrint('bts full list unavailable: $error');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  void dispose() {
    super.dispose();
  }

  Future<void> _open(ClipItem item) async {
    final index = _clips.indexWhere((clip) => clip.number == item.number);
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
  }

  String _duration(double seconds) {
    final total = seconds.round();
    final minutes = total ~/ 60;
    final remainder = total % 60;
    return '${arabicNumber(minutes)}:${arabicNumber(remainder)}';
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
      itemBuilder: (context, item, _) => MediaGridCard(
        imageUrl: item.posterUrl,
        title: item.title ?? 'مقطع ${arabicNumber(item.number)}',
        subtitle: _duration(item.seconds),
        showPlayIcon: true,
        onTap: () => _open(item),
      ),
    );
  }
}
