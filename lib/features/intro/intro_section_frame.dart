part of 'intro_section.dart';

extension IntroSectionFrame on IntroSectionState {
  Widget _buildState(BuildContext context, IntroState state) {
    final reduced = Layout.reduceMotion(context);
    _syncBackgroundTicker(state.phase == IntroPhase.released || reduced);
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
    final incoming = forward ? state.target : state.from;
    final under = forward ? state.from : state.target;
    _configureDurations(reduced, moving);
    return ValueListenableBuilder<Offset>(
      valueListenable: _mouse,
      builder: (context, mouse, _) => TweenAnimationBuilder<Offset>(
        tween: Tween<Offset>(end: mouse),
        duration: const Duration(milliseconds: 80),
        curve: Curves.easeOutCubic,
        builder: (context, smoothedMouse, _) => AnimatedBuilder(
          animation: _motion,
          builder: (context, _) => _buildFrame(
            state: state,
            size: size,
            reduced: reduced,
            moving: moving,
            forward: forward,
            incoming: incoming,
            under: under,
            mouse: smoothedMouse,
          ),
        ),
      ),
    );
  }

  void _configureDurations(bool reduced, bool moving) {
    final motionDuration = Duration(milliseconds: reduced ? 250 : 1150);
    final releaseDuration = Duration(milliseconds: reduced ? 250 : 950);
    if (_release.duration != releaseDuration) _release.duration = releaseDuration;
    if (moving && _motion.duration != motionDuration) _motion.duration = motionDuration;
  }

  Widget _buildFrame({
    required IntroState state,
    required Size size,
    required bool reduced,
    required bool moving,
    required bool forward,
    required int incoming,
    required int under,
    required Offset mouse,
  }) {
    final p = reduced ? _motion.value : ease(_motion.value);
    final pose = introPose(incoming: incoming, progress: p, size: size, forward: forward);
    final top = IntroSlide(
      index: incoming,
      size: size,
      openingExit: incoming == 0 ? p : 0,
      parallax: reduced ? Offset.zero : Offset(mouse.dx * size.width * .14, mouse.dy * size.height * .14),
      reduceMotion: reduced,
      live: forward && p > .55,
      backgroundTime: _backgroundTime,
      mouse: _mouse,
      bgOffset: reduced ? Offset.zero : pose.bgOffsetTop,
      closingProgress: incoming == 7 && forward ? p : 1,
    );
    final base = IntroSlide(
      index: under,
      size: size,
      openingExit: under == 0 ? p : 0,
      parallax: reduced ? Offset.zero : Offset(-mouse.dx * size.width * .06, -mouse.dy * size.height * .06),
      reduceMotion: reduced,
      live: !forward && p < .45,
      backgroundTime: _backgroundTime,
      mouse: _mouse,
      bgOffset: reduced ? Offset.zero : pose.bgOffsetUnder,
    );
    return composeIntroSlides(
      state: state,
      size: size,
      reduced: reduced,
      moving: moving,
      progress: p,
      pose: pose,
      top: top,
      under: base,
    );
  }
}
