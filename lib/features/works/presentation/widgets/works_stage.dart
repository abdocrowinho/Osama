import 'package:flutter/material.dart';
import 'package:osama_marble/app/theme/app_palette.dart';
import 'package:osama_marble/core/responsive/layout.dart';
import 'package:osama_marble/core/widgets/scroll_offset_scope.dart';
import 'package:osama_marble/features/works/domain/entities/work_item.dart';
import 'package:osama_marble/features/works/presentation/widgets/works_camera.dart';
import 'package:osama_marble/features/works/presentation/widgets/works_heading.dart';
import 'package:osama_marble/features/works/presentation/widgets/works_layout.dart';
import 'package:osama_marble/features/works/presentation/widgets/works_world.dart';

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
  final ValueNotifier<double> _pinnedTop = ValueNotifier(0);
  final ValueNotifier<int?> _hoveredIndex = ValueNotifier(null);
  ValueNotifier<double>? _scrollNotifier;
  double _scrollOffset = 0;
  double _sectionStart = 0;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final next = context
        .getInheritedWidgetOfExactType<ScrollOffsetScope>()
        ?.notifier;
    if (!identical(next, _scrollNotifier)) {
      _scrollNotifier?.removeListener(_handleScroll);
      _scrollNotifier = next;
      _scrollOffset = next?.value ?? 0;
      next?.addListener(_handleScroll);
    }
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
    _completeProgress.dispose();
    _pinnedTop.dispose();
    _hoveredIndex.dispose();
    super.dispose();
  }

  void _handleScroll() {
    _scrollOffset = _scrollNotifier?.value ?? 0;
    _updateScrollValues();
  }

  void _scheduleMeasure() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final render = _trackKey.currentContext?.findRenderObject();
      if (render is! RenderBox || !render.hasSize || !mounted) return;
      _sectionStart = render.localToGlobal(Offset.zero).dy + _scrollOffset;
      _updateScrollValues();
    });
  }

  void _updateScrollValues() {
    final viewport = MediaQuery.sizeOf(context);
    final mobile = viewport.width < 760;
    final trackHeight = _trackHeight(viewport.height, mobile);
    final maxScroll = trackHeight - viewport.height;
    _progress.value = maxScroll <= 0
        ? 1
        : clamp01((_scrollOffset - _sectionStart) / maxScroll);
    _pinnedTop.value = (_scrollOffset - _sectionStart)
        .clamp(0.0, maxScroll)
        .toDouble();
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
    final layout = _layoutFor(viewport, mobile, reduceMotion, windowHeight);
    final world = _world(layout, mobile, reduceMotion);

    if (reduceMotion) return _staticStage(context, viewport.width, layout, world);
    _scheduleMeasure();
    return _pinnedTrack(
      context,
      viewport,
      mobile,
      windowTop,
      windowHeight,
      layout,
      world,
    );
  }

  WorksLayoutResult _layoutFor(
    Size viewport,
    bool mobile,
    bool reduceMotion,
    double windowHeight,
  ) {
    if (reduceMotion && mobile) {
      return mobileStaticWorksLayout(
        count: widget.items.length,
        windowWidth: viewport.width,
      );
    }
    if (mobile) {
      return mobileWorksLayout(
        count: widget.items.length,
        windowWidth: viewport.width,
        windowHeight: windowHeight,
      );
    }
    return desktopWorksLayout(
      count: widget.items.length,
      windowWidth: viewport.width,
      windowHeight: windowHeight,
    );
  }

  Widget _world(WorksLayoutResult layout, bool mobile, bool reduceMotion) =>
      RepaintBoundary(
        child: WorksWorld(
          items: widget.items,
          layout: layout,
          mobile: mobile,
          reduceMotion: reduceMotion,
          progress: reduceMotion ? _completeProgress : _progress,
          hoveredIndex: _hoveredIndex,
          onHoverChanged: (index) => _hoveredIndex.value = index,
        ),
      );

  Widget _staticStage(
    BuildContext context,
    double width,
    WorksLayoutResult layout,
    Widget world,
  ) =>
      ColoredBox(
        color: context.palette.background,
        child: Padding(
          padding: EdgeInsets.symmetric(
            horizontal: Layout.horizontalPadding(context),
            vertical: Layout.sectionSpacing(context),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              WorksHeading(width: width),
              const SizedBox(height: 28),
              SizedBox(height: layout.worldHeight, child: world),
            ],
          ),
        ),
      );

  Widget _pinnedTrack(
    BuildContext context,
    Size viewport,
    bool mobile,
    double windowTop,
    double windowHeight,
    WorksLayoutResult layout,
    Widget world,
  ) {
    final trackHeight = _trackHeight(viewport.height, mobile);
    return ColoredBox(
      color: context.palette.background,
      child: SizedBox(
        key: _trackKey,
        height: trackHeight,
        child: Stack(
          children: [
            ValueListenableBuilder<double>(
              valueListenable: _pinnedTop,
              child: _stageFrame(
                context,
                viewport,
                mobile,
                windowTop,
                windowHeight,
                layout,
                world,
              ),
              builder: (context, top, child) => Positioned(
                top: top,
                left: 0,
                right: 0,
                height: viewport.height,
                child: child!,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _stageFrame(
    BuildContext context,
    Size viewport,
    bool mobile,
    double windowTop,
    double windowHeight,
    WorksLayoutResult layout,
    Widget world,
  ) =>
      ClipRect(
        child: ColoredBox(
          color: context.palette.background,
          child: Stack(
            children: [
              Positioned(
                top: viewport.height * .055,
                left: Layout.horizontalPadding(context),
                right: Layout.horizontalPadding(context),
                child: WorksHeading(width: viewport.width),
              ),
              _imageWindow(
                viewport,
                mobile,
                windowTop,
                windowHeight,
                layout,
                world,
              ),
            ],
          ),
        ),
      );

  Widget _imageWindow(
    Size viewport,
    bool mobile,
    double windowTop,
    double windowHeight,
    WorksLayoutResult layout,
    Widget world,
  ) =>
      Positioned(
        top: viewport.height * windowTop,
        left: 0,
        right: 0,
        bottom: 0,
        child: ClipRect(
          child: ValueListenableBuilder<double>(
            valueListenable: _progress,
            child: world,
            builder: (context, progress, child) => _cameraWindow(
              progress,
              viewport,
              mobile,
              windowHeight,
              layout,
              child!,
            ),
          ),
        ),
      );

  Widget _cameraWindow(
    double progress,
    Size viewport,
    bool mobile,
    double windowHeight,
    WorksLayoutResult layout,
    Widget world,
  ) {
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
        offset: Offset(camera.translateX, camera.translateY),
        child: Transform.scale(
          alignment: Alignment.topLeft,
          scale: camera.scale,
          child: world,
        ),
      ),
    );
  }
}
