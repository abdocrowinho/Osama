import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:osama_marble/app/theme/app_palette.dart';
import 'package:osama_marble/app/theme/app_text.dart';
import 'package:osama_marble/core/responsive/layout.dart';
import 'package:osama_marble/core/widgets/scroll_offset_scope.dart';
import 'package:osama_marble/features/works/domain/entities/work_item.dart';
import 'package:osama_marble/features/works/presentation/cubit/works_cubit.dart';
import 'package:osama_marble/features/works/presentation/intent/works_intent.dart';
import 'package:osama_marble/features/works/presentation/widgets/work_polaroid.dart';
import 'package:osama_marble/features/works/presentation/widgets/works_camera.dart';
import 'package:osama_marble/features/works/presentation/widgets/works_layout.dart';
import 'package:osama_marble/features/works/presentation/widgets/works_threads_painter.dart';

class WorksStage extends StatefulWidget {
  const WorksStage({super.key, required this.items});
  final List<WorkItem> items;

  @override
  State<WorksStage> createState() => _WorksStageState();
}

class _WorksStageState extends State<WorksStage> {
  final GlobalKey _trackKey = GlobalKey();
  final ValueNotifier<double> _progress = ValueNotifier(0);
  final ValueNotifier<double> _completeProgress = ValueNotifier(1);
  final ValueNotifier<double> _scrollPosition = ValueNotifier(0);
  ValueNotifier<double>? _scrollNotifier;
  double _scrollOffset = 0;
  double _sectionStart = 0;
  bool _hasMeasured = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final next = context
        .getInheritedWidgetOfExactType<ScrollOffsetScope>()
        ?.notifier;
    if (identical(next, _scrollNotifier)) return;
    _scrollNotifier?.removeListener(_handleScroll);
    _scrollNotifier = next;
    _scrollOffset = next?.value ?? 0;
    next?.addListener(_handleScroll);
    _scheduleMeasure();
  }

  @override
  void didUpdateWidget(covariant WorksStage oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.items.length != widget.items.length) _scheduleMeasure();
  }

  @override
  void dispose() {
    _scrollNotifier?.removeListener(_handleScroll);
    _progress.dispose();
    _scrollPosition.dispose();
    _completeProgress.dispose();
    super.dispose();
  }

  void _handleScroll() {
    _scrollOffset = _scrollNotifier?.value ?? 0;
    _updateProgress();
    _updatePinnedPosition();
  }

  void _scheduleMeasure() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final render = _trackKey.currentContext?.findRenderObject();
      if (render is! RenderBox || !render.hasSize || !mounted) return;
      final nextStart = render.localToGlobal(Offset.zero).dy + _scrollOffset;
      if (!_hasMeasured || (nextStart - _sectionStart).abs() > .5) {
        _sectionStart = nextStart;
        _hasMeasured = true;
        _updateProgress();
        _updatePinnedPosition();
      }
    });
  }

  void _updateProgress() {
    final viewport = MediaQuery.sizeOf(context);
    final mobile = viewport.width < 760;
    final maxScroll = _trackHeight(viewport.height, mobile) - viewport.height;
    _progress.value = maxScroll <= 0
        ? 1
        : clamp01((_scrollOffset - _sectionStart) / maxScroll);
  }

  void _updatePinnedPosition() {
    final viewport = MediaQuery.sizeOf(context);
    final mobile = viewport.width < 760;
    final maxOffset = _trackHeight(viewport.height, mobile) - viewport.height;
    _scrollPosition.value =
        (_scrollOffset - _sectionStart).clamp(0.0, maxOffset).toDouble();
  }

  double _trackHeight(double height, bool mobile) => mobile
      ? (1 + (widget.items.length - 1).clamp(0, 10000) * .55) * height
      : 4.3 * height;

  @override
  Widget build(BuildContext context) {
    final viewport = MediaQuery.sizeOf(context);
    final mobile = viewport.width < 760;
    final reduceMotion = Layout.reduceMotion(context);
    final windowTop = mobile ? .25 : .31;
    final windowHeight = viewport.height * (1 - windowTop);
    final layout = reduceMotion && mobile
        ? mobileStaticWorksLayout(
            count: widget.items.length,
            windowWidth: viewport.width,
          )
        : mobile
        ? mobileWorksLayout(
            count: widget.items.length,
            windowWidth: viewport.width,
            windowHeight: windowHeight,
          )
        : desktopWorksLayout(
            count: widget.items.length,
            windowWidth: viewport.width,
            windowHeight: windowHeight,
          );
    final world = RepaintBoundary(
      child: _buildWorld(
        context,
        layout,
        mobile,
        reduceMotion,
        reduceMotion ? _completeProgress : _progress,
      ),
    );

    if (reduceMotion) {
      return ColoredBox(
        color: context.palette.background,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: Layout.horizontalPadding(context),
            vertical: Layout.sectionSpacing(context),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _heading(context, viewport.width),
              const SizedBox(height: 28),
              SizedBox(height: layout.worldHeight, child: world),
            ],
          ),
        ),
      );
    }

    _scheduleMeasure();
    final trackHeight = _trackHeight(viewport.height, mobile);
    return ColoredBox(
      color: context.palette.background,
      child: SizedBox(
        key: _trackKey,
        height: trackHeight,
        child: Stack(
          children: [
            ValueListenableBuilder<double>(
              valueListenable: _scrollPosition,
              child: ClipRect(
                child: ColoredBox(
                  color: context.palette.background,
                  child: Stack(
                    children: [
                      Positioned(
                        top: viewport.height * .055,
                        left: Layout.horizontalPadding(context),
                        right: Layout.horizontalPadding(context),
                        child: _heading(context, viewport.width),
                      ),
                      Positioned(
                        top: viewport.height * windowTop,
                        left: 0,
                        right: 0,
                        bottom: 0,
                        child: ClipRect(
                          child: ValueListenableBuilder<double>(
                            valueListenable: _progress,
                            child: world,
                            builder: (context, progress, child) {
                              final camera = mobile
                                  ? mobileWorksCamera(
                                      progress: progress,
                                      windowWidth: viewport.width,
                                      windowHeight: windowHeight,
                                      centers: layout.centers,
                                    )
                                  : desktopWorksCamera(
                                      progress: progress,
                                      windowWidth: viewport.width,
                                      windowHeight: windowHeight,
                                      worldWidth: layout.worldWidth,
                                      worldHeight: layout.worldHeight,
                                    );
                              return IgnorePointer(
                                ignoring: !mobile && camera.scale <= .95,
                                child: Transform.translate(
                                  offset: Offset(
                                    camera.translateX,
                                    camera.translateY,
                                  ),
                                  child: Transform.scale(
                                    alignment: Alignment.topLeft,
                                    scale: camera.scale,
                                    child: child,
                                  ),
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              builder: (context, scroll, child) {
                return Positioned(
                  top: scroll,
                  left: 0,
                  right: 0,
                  height: viewport.height,
                  child: child!,
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWorld(
    BuildContext context,
    WorksLayoutResult layout,
    bool mobile,
    bool reduceMotion,
    ValueListenable<double> progress,
  ) {
    return SizedBox(
      width: layout.worldWidth,
      height: layout.worldHeight,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: WorksThreadsPainter(
                layout: layout,
                progress: progress,
                mobile: mobile,
              ),
            ),
          ),
          for (var index = 0; index < widget.items.length; index++)
            _positionedCard(context, index, layout, mobile, reduceMotion),
        ],
      ),
    );
  }

  Widget _positionedCard(
    BuildContext context,
    int index,
    WorksLayoutResult layout,
    bool mobile,
    bool reduceMotion,
  ) {
    final center = layout.centers[index];
    final item = widget.items[index];
    return Positioned(
      key: ValueKey(item.number),
      left: center.x - layout.cardWidth / 2,
      top: center.y - layout.cardHeight / 2,
      width: layout.cardWidth,
      child: WorkPolaroid(
        item: item,
        width: layout.cardWidth,
        rotation: layout.rotations[index],
        pinColor: workThreadColors[index % workThreadColors.length],
        interactive: true,
        hoverEnabled: !mobile,
        showPin: !reduceMotion,
        onTap: () => context.read<WorksCubit>().onIntent(WorkOpened(item.number)),
      ),
    );
  }

  Widget _heading(BuildContext context, double width) {
    final size = (width * .054).clamp(34.0, 78.0).toDouble();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('٠٣', style: AppText.label(color: context.palette.brass)),
            const SizedBox(width: 10),
            Container(width: 24, height: 1, color: context.palette.brass),
            const SizedBox(width: 10),
            Text('أعمالنا', style: AppText.label(color: context.palette.muted)),
          ],
        ),
        const SizedBox(height: 12),
        FittedBox(
          fit: BoxFit.scaleDown,
          alignment: AlignmentDirectional.centerEnd,
          child: Text(
            'حجرٌ يترك أثره في المكان',
            textAlign: TextAlign.right,
            maxLines: 1,
            style: AppText.display(size, color: context.palette.textPrimary),
          ),
        ),
      ],
    );
  }
}
