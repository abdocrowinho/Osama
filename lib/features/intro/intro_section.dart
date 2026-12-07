import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/scheduler.dart' show Ticker;
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:osama_marble/core/responsive/layout.dart';
import 'package:osama_marble/features/intro/intro_pose.dart';
import 'package:osama_marble/features/intro/intro_input_gate.dart';
import 'package:osama_marble/features/intro/intro_indicators.dart';
import 'package:osama_marble/features/intro/intro_slide.dart';
import 'package:osama_marble/features/intro/intro_slide_transition.dart';
import 'package:osama_marble/features/intro/presentation/cubit/intro_cubit.dart';
import 'package:osama_marble/features/intro/presentation/intent/intro_intent.dart';
import 'package:osama_marble/features/intro/presentation/state/intro_state.dart';

class IntroSection extends StatefulWidget {
  const IntroSection({super.key, this.onReleased, this.onReentered});
  final ValueChanged<bool>? onReleased;
  final VoidCallback? onReentered;

  @override
  State<IntroSection> createState() => IntroSectionState();
}

class IntroSectionState extends State<IntroSection> with TickerProviderStateMixin, WidgetsBindingObserver {
  late final IntroCubit _cubit;
  late final AnimationController _motion;
  late final AnimationController _release;
  late final Ticker _backgroundTicker;
  final ValueNotifier<double> _backgroundTime = ValueNotifier(0);
  Duration _backgroundElapsed = Duration.zero;
  bool _appVisible = true;
  final FocusNode _focus = FocusNode();
  final ValueNotifier<Offset> _mouse = ValueNotifier(Offset.zero);
  final IntroInputGate _inputGate = IntroInputGate();
  double _dragDistance = 0;
  bool _releaseAnimation = false;
  bool _reenterAnimation = false;

  bool get isReleased => _cubit.state.phase == IntroPhase.released;

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    _appVisible = state == AppLifecycleState.resumed;
    _syncBackgroundTicker(isReleased || Layout.reduceMotion(context));
  }

  void _syncBackgroundTicker(bool disabled) {
    if (disabled || !_appVisible) {
      if (_backgroundTicker.isActive) {
        _backgroundElapsed += _backgroundTicker.lastElapsedDuration ?? Duration.zero;
        _backgroundTicker.stop();
      }
    } else if (!_backgroundTicker.isActive) {
      _backgroundTicker.start();
    }
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _cubit = IntroCubit();
    _motion = AnimationController(vsync: this, duration: const Duration(milliseconds: 1150))..addStatusListener(_onMotionStatus);
    _release = AnimationController(vsync: this, duration: const Duration(milliseconds: 950))..addStatusListener(_onReleaseStatus);
    _backgroundTicker = createTicker((elapsed) {
      _backgroundTime.value =
          (_backgroundElapsed + elapsed).inMicroseconds / Duration.microsecondsPerSecond;
    })..start();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _inputGate.dispose();
    _backgroundTicker.dispose();
    _backgroundTime.dispose();
    _motion.dispose();
    _release.dispose();
    _focus.dispose();
    _mouse.dispose();
    _cubit.close();
    super.dispose();
  }

  void releaseForNavigation(VoidCallback afterRelease) {
    if (isReleased) { afterRelease(); return; }
    _motion.stop();
    _configureDurations(Layout.reduceMotion(context), false);
    _releaseAnimation = true;
    _release.forward(from: 0).then((_) => afterRelease());
  }

  void reenterHome() {
    if (!isReleased) { _motion.stop(); _cubit.onIntent(const IntroReenterHome()); return; }
    _reenterAnimation = true;
    _configureDurations(Layout.reduceMotion(context), false);
    _cubit.onIntent(const IntroReenterHome());
    widget.onReentered?.call();
    widget.onReleased?.call(false);
    _release.reverse(from: 1).then((_) => _reenterAnimation = false);
  }

  void reenterLast() {
    if (!isReleased) return;
    _reenterAnimation = true;
    _configureDurations(Layout.reduceMotion(context), false);
    _cubit.onIntent(const IntroReenter(0));
    widget.onReleased?.call(false);
    _release.reverse(from: 1);
  }

  void _onMotionStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed && status != AnimationStatus.dismissed) return;
    if (_cubit.state.target == 8) {
      _releaseAnimation = true;
      _release.forward(from: 0);
    } else {
      _cubit.onIntent(const IntroAnimationFinished());
    }
  }

  void _onReleaseStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && _releaseAnimation) {
      _cubit.onIntent(const IntroForceReleased());
      widget.onReleased?.call(true);
      _releaseAnimation = false;
    } else if (status == AnimationStatus.dismissed && _reenterAnimation) {
      if (_cubit.state.reentering) _cubit.onIntent(const IntroAnimationFinished());
      _reenterAnimation = false;
      _releaseAnimation = false;
    }
  }

  void _step(bool forward) {
    _configureDurations(Layout.reduceMotion(context), true);
    if (isReleased) {
      if (!forward) reenterLast();
      return;
    }
    if (_cubit.state.phase != IntroPhase.idle) return;
    if (forward && _cubit.state.index == 7) {
      _cubit.onIntent(const IntroNext());
      _releaseAnimation = true;
      _release.forward(from: 0);
      return;
    }
    _cubit.onIntent(forward ? const IntroNext() : const IntroPrevious());
    if (!_cubit.state.busy || _cubit.state.target == 8) return;
    if (forward) { _motion.forward(from: 0); } else { _motion.reverse(from: 1); }
  }

  void _consumeDelta(double dy) {
    if (_inputGate.consume(dy, busy: _cubit.state.busy || isReleased)) _step(dy > 0);
  }

  void _onPointerSignal(PointerSignalEvent event) {
    if (event is PointerScrollEvent) _consumeDelta(event.scrollDelta.dy);
  }

  void _onPanZoom(PointerPanZoomUpdateEvent event) => _consumeDelta(event.panDelta.dy);

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is! KeyDownEvent) return KeyEventResult.ignored;
    switch (event.logicalKey) {
      case LogicalKeyboardKey.arrowDown:
      case LogicalKeyboardKey.pageDown:
      case LogicalKeyboardKey.space:
        if (_inputGate.consume(7, busy: _cubit.state.busy || isReleased)) _step(true);
        return KeyEventResult.handled;
      case LogicalKeyboardKey.arrowUp:
      case LogicalKeyboardKey.pageUp:
        if (_inputGate.consume(-7, busy: _cubit.state.busy || isReleased)) _step(false);
        return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  void _onDragStart(DragStartDetails details) => _dragDistance = 0;
  void _onDragUpdate(DragUpdateDetails details) => _dragDistance += details.delta.dy;

  void _onDragEnd(DragEndDetails details) {
    final velocity = details.velocity.pixelsPerSecond.dy;
    if (_dragDistance.abs() > 45 || velocity.abs() > 650) {
      _step(_dragDistance < 0 || velocity < -650);
    }
    _dragDistance = 0;
  }

  void _onMouse(PointerEvent event, Size size) {
    _mouse.value = Offset(
      ((event.localPosition.dx / size.width) * 2 - 1).clamp(-1.0, 1.0),
      ((event.localPosition.dy / size.height) * 2 - 1).clamp(-1.0, 1.0),
    );
  }

  @override
  Widget build(BuildContext context) => BlocProvider.value(
    value: _cubit,
    child: BlocBuilder<IntroCubit, IntroState>(
      builder: (context, state) {
        final reduced = Layout.reduceMotion(context);
        _syncBackgroundTicker(state.phase == IntroPhase.released || reduced);
        return TickerMode(
        enabled: state.phase != IntroPhase.released,
        child: Offstage(
          offstage: state.phase == IntroPhase.released,
        child: Focus(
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
                child: Stack(fit: StackFit.expand, children: [
                  AnimatedBuilder(
                    animation: _release,
                    builder: (context, child) {
                      final progress = const Cubic(.76, 0, .24, 1).transform(_release.value);
                      return Layout.reduceMotion(context)
                          ? Opacity(opacity: 1 - progress, child: child)
                          : Transform.translate(
                              offset: Offset(0, -MediaQuery.sizeOf(context).height * progress),
                              child: child,
                            );
                    },
                    child: Stack(fit: StackFit.expand, children: [
                      _buildSlides(context, state, Layout.reduceMotion(context)),
                      IntroIndicators(index: state.index, target: state.target, busy: state.busy, size: MediaQuery.sizeOf(context)),
                    ]),
                  ),
                ]),
              ),
            ),
          ),
        ),
        ),
      );
      },
    ),
  );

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
    return composeIntroSlides(state: state, size: size, reduced: reduced, moving: moving, progress: p, pose: pose, top: top, under: base);
  }



}
