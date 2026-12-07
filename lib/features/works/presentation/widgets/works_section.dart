import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:osama_marble/app/theme/app_palette.dart';
import 'package:osama_marble/core/responsive/layout.dart';
import 'package:osama_marble/core/widgets/scroll_offset_scope.dart';
import 'package:osama_marble/core/widgets/section_heading.dart';
import 'package:osama_marble/features/works/domain/entities/work_item.dart';
import 'package:osama_marble/features/works/presentation/cubit/works_cubit.dart';
import 'package:osama_marble/features/works/presentation/state/works_state.dart';
import 'package:osama_marble/features/works/presentation/widgets/work_collage.dart';
import 'package:osama_marble/features/works/presentation/widgets/works_zoom_stage.dart';

class WorksSection extends StatefulWidget {
  const WorksSection({super.key});

  @override
  State<WorksSection> createState() => _WorksSectionState();
}

class _WorksSectionState extends State<WorksSection> {
  final GlobalKey _trackKey = GlobalKey();
  double _sectionStart = 0;
  bool _hasMeasured = false;
  bool _showAllMobile = false;

  @override
  Widget build(BuildContext context) {
    final offset = ScrollOffsetScope.of(context);
    final size = MediaQuery.sizeOf(context);
    final mobile = size.width < Layout.mobileBreakpoint;
    final reduceMotion = Layout.reduceMotion(context);

    return BlocBuilder<WorksCubit, WorksState>(
      builder: (context, state) {
        if (reduceMotion) return _staticSection(context, state.works);
        _scheduleMeasure(offset);
        final trackHeight = size.height * 2.6;
        final maxPinned = trackHeight - size.height;
        final localOffset = offset - _sectionStart;
        final pinned = localOffset.clamp(0.0, maxPinned).toDouble();
        final progress =
            (localOffset / maxPinned).clamp(0.0, 1.0).toDouble();
        return Column(
          children: [
            SizedBox(
              key: _trackKey,
              height: trackHeight,
              child: Stack(
                children: [
                  Positioned(
                    top: pinned,
                    left: 0,
                    right: 0,
                    height: size.height,
                    child: ClipRect(
                      child: WorksZoomStage(
                        items: state.works,
                        progress: progress,
                        size: size,
                      ),
                    ),
                  ),
                ],
              ),
            ),
            if (mobile) _mobileAfterStage(state.works),
          ],
        );
      },
    );
  }

  void _scheduleMeasure(double offset) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final render = _trackKey.currentContext?.findRenderObject();
      if (render is! RenderBox || !render.hasSize) return;
      final nextStart = render.localToGlobal(Offset.zero).dy + offset;
      if (!_hasMeasured || (nextStart - _sectionStart).abs() > 1) {
        if (!mounted) return;
        setState(() {
          _sectionStart = nextStart;
          _hasMeasured = true;
        });
      }
    });
  }

  Widget _staticSection(BuildContext context, List<WorkItem> items) {
    final mobile = Layout.isMobile(context);
    return Container(
      color: context.palette.surface,
      padding: EdgeInsets.symmetric(vertical: Layout.sectionSpacing(context)),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: Layout.maxContentWidth),
          child: Padding(
            padding: EdgeInsets.symmetric(
              horizontal: Layout.horizontalPadding(context),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                  const SectionHeading(
                    number: '٠٣',
                    label: 'أعمالنا',
                    title: 'حجرٌ يترك أثره في المكان',
                  ),
                  const SizedBox(height: 26),
                  WorkCollage(
                    items: items,
                    reveal: false,
                    revealImmediately: true,
                    interactive: true,
                    showPins: false,
                    forceAll: mobile && _showAllMobile,
                  ),
                  if (mobile && items.length > 8) ...[
                    const SizedBox(height: 18),
                    _moreButton(),
                  ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _mobileAfterStage(List<WorkItem> items) {
    if (items.length <= 8) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 48),
      child: Column(
        children: [
          _moreButton(),
          if (_showAllMobile) ...[
            const SizedBox(height: 20),
            WorkCollage(
              items: items,
              forceAll: true,
              showPins: false,
              reveal: false,
              revealImmediately: true,
              interactive: true,
            ),
          ],
        ],
      ),
    );
  }

  Widget _moreButton() => GestureDetector(
        onTap: () => setState(() => _showAllMobile = !_showAllMobile),
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0xFFC9A96A)),
            borderRadius: BorderRadius.circular(30),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 11),
            child: Text(
              _showAllMobile ? 'عرض أقل' : 'شاهد المزيد',
              style: const TextStyle(
                color: Color(0xFFC9A96A),
                fontSize: 13,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ),
      );
}
