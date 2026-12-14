part of 'intro_section.dart';

extension IntroSectionFrame on IntroSectionState {
  Widget _buildState(BuildContext context, IntroState state) {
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

  Widget _buildStage(BuildContext context, IntroState state) => ColoredBox(
        color: introBackground,
        child: Stack(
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
        ),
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
    // Released: no slides exist, so nothing keeps animating behind the page.
    if (state.phase == IntroPhase.released) return const SizedBox.shrink();
    final moving = state.busy && state.target < 8 && state.from != state.target;
    final forward = state.target > state.from;
    final current = moving ? state.target : state.index;
    final top = moving ? (forward ? state.target : state.from) : current;
    final under = forward ? state.from : state.target;
    _configureDurations(reduced);
    return Stack(
      fit: StackFit.expand,
      children: [
        for (final index in [if (moving) under, top])
          IntroSlideLayer(
            key: ValueKey('intro-slide-$index'),
            animation: _motion,
            size: MediaQuery.sizeOf(context),
            topIndex: top,
            isTop: index == top,
            moving: moving,
            forward: forward,
            reduceMotion: reduced,
            child: IntroSlide(
              index: index,
              size: MediaQuery.sizeOf(context),
              mouse: _mouse,
              active: index == current,
              reduceMotion: reduced,
            ),
          ),
      ],
    );
  }

  void _configureDurations(bool reduced) {
    final motionDuration = Duration(milliseconds: reduced ? 250 : 1150);
    final releaseDuration = Duration(milliseconds: reduced ? 250 : 950);
    if (_release.duration != releaseDuration) _release.duration = releaseDuration;
    if (_motion.duration != motionDuration) _motion.duration = motionDuration;
  }


}
