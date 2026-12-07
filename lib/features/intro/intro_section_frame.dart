part of 'intro_section.dart';

extension IntroSectionFrame on IntroSectionState {
  Widget _buildState(BuildContext context, IntroState state) {
    final reduced = Layout.reduceMotion(context);
    _syncBackgroundTicker(
      state.phase == IntroPhase.released || reduced ||
          _motion.isAnimating || _release.isAnimating,
    );
    return TickerMode(
      enabled: state.phase != IntroPhase.released,
      child: Offstage(
        offstage: state.phase == IntroPhase.released,
        child: _buildInputSurface(context, state),
      ),
    );
  }

  Widget _buildInputSurface(BuildContext context, IntroState state) => Focus(
    focusNode: _focus,
    autofocus: true,
    onKeyEvent: _onKey,
    child: Listener(
      behavior: HitTestBehavior.opaque,
      onPointerSignal: _onPointerSignal,
      onPointerPanZoomUpdate: _onPanZoom,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onVerticalDragStart: _onDragStart,
        onVerticalDragUpdate: _onDragUpdate,
        onVerticalDragEnd: _onDragEnd,
        child: MouseRegion(
          onHover: (event) => _onMouse(event, MediaQuery.sizeOf(context)),
          onExit: (_) => _mouse.value = Offset.zero,
          child: _buildStage(context, state),
        ),
      ),
    ),
  );

  Widget _buildStage(BuildContext context, IntroState state) => Stack(
    fit: StackFit.expand,
    children: [
      AnimatedBuilder(
        animation: _release,
        builder: (context, child) => _buildReleaseLayer(context, child!),
        child: Stack(
          fit: StackFit.expand,
          children: [
            _buildSlides(context, state, Layout.reduceMotion(context)),
            IntroIndicators(
              index: state.index,
              target: state.target,
              busy: state.busy,
              size: MediaQuery.sizeOf(context),
            ),
          ],
        ),
      ),
    ],
  );

  Widget _buildReleaseLayer(BuildContext context, Widget child) {
    final progress = const Cubic(.76, 0, .24, 1).transform(_release.value);
    if (Layout.reduceMotion(context)) {
      return Opacity(opacity: 1 - progress, child: child);
    }
    return Transform.translate(
      offset: Offset(0, -MediaQuery.sizeOf(context).height * progress),
      child: child,
    );
  }

  Widget _buildSlides(BuildContext context, IntroState state, bool reduced) {
    final size = MediaQuery.sizeOf(context);
    final moving = state.busy && state.target < 8 && state.from != state.target;
    final forward = state.target > state.from;
    final topIndex = moving ? (forward ? state.target : state.from) : state.index;
    final underIndex = moving ? (forward ? state.from : state.target) : state.index;
    _configureDurations(reduced, moving);
    final progress = reduced ? _motion.value : ease(_motion.value);
    _liveStamp = _liveKey(state, progress);
    final top = _slide(
      index: topIndex,
      state: state,
      progress: progress,
      size: size,
      reduced: reduced,
      bgOffset: _topBgOffset,
    );
    final under = moving
        ? _slide(
            index: underIndex,
            state: state,
            progress: progress,
            size: size,
            reduced: reduced,
            bgOffset: _underBgOffset,
          )
        : const SizedBox.shrink();
    return composeIntroSlides(
      state: state,
      size: size,
      reduced: reduced,
      moving: moving,
      forward: forward,
      topIndex: topIndex,
      underIndex: underIndex,
      animation: _motion,
      top: top,
      under: under,
      topBgOffset: _topBgOffset,
      underBgOffset: _underBgOffset,
      openingExit: _openingExit,
      closingProgress: _closingProgress,
    );
  }

  Widget _slide({
    required int index,
    required IntroState state,
    required double progress,
    required Size size,
    required bool reduced,
    required ValueNotifier<Offset> bgOffset,
  }) => IntroSlide(
    index: index,
    size: size,
    reduceMotion: reduced,
    live: isSlideLive(index: index, state: state, progress: progress),
    visible: true,
    backgroundTime: _backgroundTime,
    mouse: _mouse,
    bgOffset: bgOffset,
    openingExit: _openingExit,
    closingProgress: _closingProgress,
  );

  String _liveKey(IntroState state, double progress) {
    if (!state.busy || state.target >= 8 || state.from == state.target) {
      return '${state.index}:true';
    }
    final forward = state.target > state.from;
    final top = forward ? state.target : state.from;
    final under = forward ? state.from : state.target;
    return '${isSlideLive(index: top, state: state, progress: progress)}:'
        '${isSlideLive(index: under, state: state, progress: progress)}';
  }

  void _configureDurations(bool reduced, bool moving) {
    final motionDuration = Duration(milliseconds: reduced ? 250 : 1150);
    final releaseDuration = Duration(milliseconds: reduced ? 250 : 950);
    if (_release.duration != releaseDuration) _release.duration = releaseDuration;
    if (_motion.duration != motionDuration) _motion.duration = motionDuration;
  }

  Widget _buildReleaseLayer(BuildContext context, Widget child) {
    final progress = const Cubic(.76, 0, .24, 1).transform(_release.value);
    if (Layout.reduceMotion(context)) {
      return Opacity(opacity: 1 - progress, child: child);
    }
    return Transform.translate(
      offset: Offset(0, -MediaQuery.sizeOf(context).height * progress),
      child: child,
    );
  }
}
