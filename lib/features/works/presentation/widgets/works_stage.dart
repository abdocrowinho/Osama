import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:osama_marble/app/theme/app_palette.dart';
import 'package:osama_marble/core/responsive/layout.dart';
import 'package:osama_marble/core/widgets/scroll_offset_scope.dart';
import 'package:osama_marble/features/works/domain/entities/work_item.dart';
import 'package:osama_marble/features/works/presentation/widgets/works_heading.dart';
import 'package:osama_marble/features/works/presentation/widgets/works_stage_frame.dart';
import 'package:osama_marble/features/works/presentation/widgets/works_layout.dart';
import 'package:osama_marble/features/works/presentation/cubit/works_cubit.dart';
import 'package:osama_marble/features/works/presentation/state/works_state.dart';
import 'package:osama_marble/features/works/presentation/widgets/works_world.dart';

class WorksStage extends StatefulWidget {
  const WorksStage({super.key, required this.items});
  final List<WorkItem> items;

  @override
  State<WorksStage> createState() => _WorksStageState();
}

class _WorksStageState extends State<WorksStage>
    with SingleTickerProviderStateMixin {
  final GlobalKey _trackKey = GlobalKey();
  final ValueNotifier<double> _progress = ValueNotifier(0);
  final ValueNotifier<double> _completeProgress = ValueNotifier(1);
  final ValueNotifier<double> _desktopZoomProgress = ValueNotifier(0);
  final ValueNotifier<double> _pinnedTop = ValueNotifier(0);
  final ValueNotifier<int?> _hoveredIndex = ValueNotifier(null);
  late final AnimationController _desktopZoomController;
  ValueNotifier<double>? _scrollNotifier;
  double _scrollOffset = 0;
  double _sectionStart = 0;
  double _sectionHeight = 0;
  Size _viewport = Size.zero;
  bool _mobile = false;
  bool _desktopZoomStarted = false;
  bool _hasMeasuredTrack = false;
  WorksCubit? _cubit;
  StreamSubscription<WorksState>? _selection;
  int? _lastSelected;

  @override
  void initState() {
    super.initState();
    _desktopZoomController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    )..addListener(_handleDesktopZoomTick);
  }

  void _handleDesktopZoomTick() {
    _desktopZoomProgress.value = _desktopZoomController.value;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_selection == null) {
      _cubit = context.read<WorksCubit>();
      _lastSelected = _cubit!.state.selectedIndex;
      _selection = _cubit!.stream.listen(_onSelection);
    }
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
    if (oldWidget.items.length != widget.items.length) {
      _hoveredIndex.value = null;
      _scheduleMeasure();
    }
  }

  /// A phone closes the photo viewer back onto the wall: the page slides to the
  /// photo the reader stopped on instead of the start of the wall.
  void _onSelection(WorksState state) {
    final selected = state.selectedIndex;
    final previous = _lastSelected;
    _lastSelected = selected;
    if (selected != null || previous == null || !_mobile) return;
    final count = widget.items.length;
    if (count < 2) return;
    final maxScroll = _mobileTrackHeight(_viewport.height) - _viewport.height;
    if (maxScroll <= 0) return;
    final progress = (.96 * previous / (count - 1)).clamp(0.0, 1.0);
    ScrollOffsetScope.jump(context, _sectionStart + progress * maxScroll);
  }

  @override
  void dispose() {
    _selection?.cancel();
    _scrollNotifier?.removeListener(_handleScroll);
    _desktopZoomController
      ..removeListener(_handleDesktopZoomTick)
      ..dispose();
    _progress.dispose();
    _completeProgress.dispose();
    _desktopZoomProgress.dispose();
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
      _sectionHeight = render.size.height;
      _hasMeasuredTrack = true;
      _updateScrollValues();
    });
  }

  void _updateScrollValues() {
    // Only the mobile stage is a pinned track that reads scroll progress.
    if (_mobile) {
      final trackHeight = _mobileTrackHeight(_viewport.height);
      final maxScroll = trackHeight - _viewport.height;
      _progress.value = maxScroll <= 0
          ? 1
          : clamp01((_scrollOffset - _sectionStart) / maxScroll);
      _pinnedTop.value = (_scrollOffset - _sectionStart)
          .clamp(0.0, maxScroll)
          .toDouble();
    }

    // Start the desktop camera once the Works section first enters the
    // viewport. The animation then runs independently of scrolling.
    final sectionIsVisible = _hasMeasuredTrack &&
        _viewport.height > 0 &&
        _sectionStart <= _scrollOffset + _viewport.height &&
        _sectionStart + _sectionHeight >= _scrollOffset;
    if (!_mobile && !_desktopZoomStarted && sectionIsVisible) {
      _desktopZoomStarted = true;
      _desktopZoomController.forward();
    }
  }

  /// The mobile stage pans one card at a time, so it keeps its own track.
  /// Desktop renders the wall in normal document flow and has no track.
  double _mobileTrackHeight(double height) =>
      ((1 + (widget.items.length - 1).clamp(0, 10000) * .55) * height)
          .toDouble();

  @override
  Widget build(BuildContext context) {
    final viewport = MediaQuery.sizeOf(context);
    _viewport = viewport;
    final mobile = viewport.width < 760;
    _mobile = mobile;
    final reduceMotion = Layout.reduceMotion(context);
    final windowTop = mobile ? .25 : .31;
    final windowHeight = viewport.height * (1 - windowTop);
    final layout = _layoutFor(viewport, mobile, reduceMotion, windowHeight);
    final world = _world(layout, mobile, reduceMotion);

    if (reduceMotion) return _staticStage(context, viewport.width, layout, world);
    _scheduleMeasure();
    if (!mobile) {
      return _flowStage(context, viewport, windowHeight, layout, world);
    }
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
          // Desktop threads draw on the same camera animation as the cards, so
          // both finish together; mobile keeps its scroll-driven reveal.
          progress: reduceMotion
              ? _completeProgress
              : (mobile ? _progress : _desktopZoomProgress),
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
        color: context.palette.surface,
        child: Padding(
          padding: EdgeInsets.symmetric(
            vertical: Layout.sectionSpacing(context),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PageWidth(
                child: SizedBox(
                  width: double.infinity,
                  child: WorksHeading(width: width),
                ),
              ),
              const SizedBox(height: 28),
              SizedBox(height: layout.worldHeight, child: world),
            ],
          ),
        ),
      );

  /// Desktop keeps the wall in the document flow: the section is only as tall
  /// as its heading plus the image window, so the page scroll is the only
  /// scroll in it. The camera zoom and the threads still animate on their own
  /// once the section enters the viewport.
  Widget _flowStage(
    BuildContext context,
    Size viewport,
    double windowHeight,
    WorksLayoutResult layout,
    Widget world,
  ) =>
      ColoredBox(
        color: context.palette.surface,
        child: Padding(
          padding: EdgeInsets.symmetric(
            vertical: Layout.sectionSpacing(context),
          ),
          child: Column(
            key: _trackKey,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PageWidth(
                child: SizedBox(
                  width: double.infinity,
                  child: WorksHeading(width: viewport.width),
                ),
              ),
              const SizedBox(height: 28),
              SizedBox(
                height: layout.worldHeight,
                width: viewport.width,
                child: WorksCameraWindow(
                  viewport: viewport,
                  mobile: false,
                  windowHeight: windowHeight,
                  layout: layout,
                  world: world,
                  cameraProgress: _desktopZoomProgress,
                ),
              ),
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
    final trackHeight = _mobileTrackHeight(viewport.height);
    return ColoredBox(
      color: context.palette.surface,
      child: SizedBox(
        key: _trackKey,
        height: trackHeight,
        child: WorksStageFrame(
          viewport: viewport,
          mobile: mobile,
          windowTop: windowTop,
          windowHeight: windowHeight,
          layout: layout,
          world: world,
          // Mobile camera remains tied to scroll; desktop gets its own timer.
          cameraProgress: mobile ? _progress : _desktopZoomProgress,
          trackHeight: trackHeight,
          pinOffset: _pinnedTop,
        ),
      ),
    );
  }
}