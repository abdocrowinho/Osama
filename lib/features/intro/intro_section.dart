import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:osama_marble/core/responsive/layout.dart';
import 'package:osama_marble/features/intro/intro_pose.dart';
import 'package:osama_marble/features/intro/intro_input_gate.dart';
import 'package:osama_marble/features/intro/intro_slide.dart';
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

class IntroSectionState extends State<IntroSection> with TickerProviderStateMixin {
  late final IntroCubit _cubit;
  late final AnimationController _motion;
  late final AnimationController _release;
  final FocusNode _focus = FocusNode();
  final ValueNotifier<Offset> _mouse = ValueNotifier(Offset.zero);
  final IntroInputGate _inputGate = IntroInputGate();
  double _dragDistance = 0;
  bool _releaseAnimation = false;
  bool _reenterAnimation = false;

  bool get isReleased => _cubit.state.phase == IntroPhase.released;

  @override
  void initState() {
    super.initState();
    _cubit = IntroCubit();
    _motion = AnimationController(vsync: this, duration: const Duration(milliseconds: 1150))..addStatusListener(_onMotionStatus);
    _release = AnimationController(vsync: this, duration: const Duration(milliseconds: 950))..addStatusListener(_onReleaseStatus);
  }

  @override
  void dispose() {
    _inputGate.dispose();
    _motion.dispose();
    _release.dispose();
    _focus.dispose();
    _mouse.dispose();
    _cubit.close();
    super.dispose();
  }

  void releaseForNavigation(VoidCallback afterRelease) {
    if (isReleased) { afterRelease(); return; }
    _releaseAnimation = true;
    _release.forward(from: 0).then((_) => afterRelease());
  }

  void reenterHome() {
    if (!isReleased) { _cubit.onIntent(const IntroReenterHome()); return; }
    _reenterAnimation = true;
    _cubit.onIntent(const IntroReenterHome());
    widget.onReentered?.call();
    _release.reverse(from: 1).then((_) {
      widget.onReleased?.call(false);
      _reenterAnimation = false;
    });
  }

  void reenterLast() {
    if (!isReleased) return;
    _reenterAnimation = true;
    _cubit.onIntent(const IntroReenter(0));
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
      widget.onReleased?.call(false);
      _reenterAnimation = false;
      _releaseAnimation = false;
    }
  }

  void _step(bool forward) {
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
        _step(true);
        return KeyEventResult.handled;
      case LogicalKeyboardKey.arrowUp:
      case LogicalKeyboardKey.pageUp:
        _step(false);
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
      builder: (context, state) => Offstage(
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
                child: Stack(fit: StackFit.expand, children: [
                  AnimatedBuilder(
                    animation: _release,
                    builder: (context, child) => Layout.reduceMotion(context)
                        ? Opacity(opacity: 1 - _release.value, child: child)
                        : Transform.translate(
                            offset: Offset(0, -MediaQuery.sizeOf(context).height * _release.value),
                            child: child,
                          ),
                    child: _buildSlides(context, state, Layout.reduceMotion(context)),
                  ),
                  _progressIndicator(context, state),
                  if (state.index == 0 && !state.busy) _scrollHint(context),
                ]),
              ),
            ),
          ),
        ),
      ),
    ),
  );

  Widget _progressIndicator(BuildContext context, IntroState state) {
    final mobile = MediaQuery.sizeOf(context).width < 860;
    final active = state.busy ? state.target.clamp(0, 7) : state.index;
    return Positioned(
      left: mobile ? 8 : 22,
      top: MediaQuery.sizeOf(context).height / 2 - 100,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var i = 0; i < 8; i++)
            AnimatedContainer(
              duration: const Duration(milliseconds: 400),
              curve: Curves.easeInOut,
              width: 3,
              height: i == active ? 34 : 18,
              margin: const EdgeInsets.symmetric(vertical: 5),
              decoration: BoxDecoration(
                color: i == active ? const Color(0xFFC9A96A) : Colors.white.withValues(alpha: .42),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
        ],
      ),
    );
  }

  Widget _scrollHint(BuildContext context) => Positioned(
    bottom: MediaQuery.sizeOf(context).height * .12,
    left: 0,
    right: 0,
    child: Column(mainAxisSize: MainAxisSize.min, children: [
      const Text('SCROLL', style: TextStyle(color: Color(0xFFC9A96A), fontSize: 10, letterSpacing: 5, fontFamily: 'Plex')),
      const SizedBox(height: 12),
      TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: const Duration(milliseconds: 900),
        curve: Curves.easeInOut,
        builder: (context, value, _) => Container(
          width: 1,
          height: 30 * value,
          color: const Color(0xFFC9A96A),
        ),
        onEnd: () { if (mounted && _cubit.state.index == 0) setState(() {}); },
      ),
    ]),
  );

  Widget _buildSlides(BuildContext context, IntroState state, bool reduced) {
    final size = MediaQuery.sizeOf(context);
    final moving = state.busy && state.target < 8 && state.from != state.target;
    final forward = state.target > state.from;
    final incoming = forward ? state.target : state.from;
    final under = forward ? state.from : state.target;
    final duration = reduced ? const Duration(milliseconds: 250) : const Duration(milliseconds: 1150);
    final releaseDuration = reduced ? const Duration(milliseconds: 250) : const Duration(milliseconds: 950);
    if (_release.duration != releaseDuration) _release.duration = releaseDuration;
    if (moving && _motion.duration != duration) _motion.duration = duration;

    return AnimatedBuilder(
      animation: Listenable.merge([_motion, _mouse]),
      builder: (context, _) {
        final p = reduced ? _motion.value : ease(_motion.value);
        final pose = introPose(incoming: incoming, progress: p, size: size, forward: forward);
        final mouse = _mouse.value;
        final top = IntroSlide(index: incoming, size: size,
          openingExit: incoming == 0 ? p : 0,
          parallax: reduced ? Offset.zero : Offset(mouse.dx * size.width * .14, mouse.dy * size.height * .14),
          reduceMotion: reduced);
        final base = IntroSlide(index: under, size: size,
          openingExit: under == 0 ? p : 0,
          parallax: reduced ? Offset.zero : Offset(-mouse.dx * size.width * .06, -mouse.dy * size.height * .06),
          reduceMotion: reduced);

        if (!moving) {
          final current = state.target == 8 ? 7 : state.index;
          return IntroSlide(index: current, size: size, reduceMotion: reduced);
        }
        if (reduced) {
          return Stack(fit: StackFit.expand, children: [
            Opacity(opacity: p, child: top),
            Opacity(opacity: 1 - p, child: base),
          ]);
        }
        return Stack(fit: StackFit.expand, children: [
          Transform.translate(
            offset: pose.underOffset,
            child: Transform.scale(
              scale: pose.scale,
              child: Stack(fit: StackFit.expand, children: [
                base,
                ColoredBox(color: Colors.black.withValues(alpha: pose.shade)),
              ]),
            ),
          ),
          Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, .0006)
              ..rotateX(pose.rotateX)
              ..rotateY(pose.rotateY)
              ..translate(pose.topOffset.dx, pose.topOffset.dy),
            child: DecoratedBox(
              decoration: BoxDecoration(boxShadow: [
                BoxShadow(color: Colors.black.withValues(alpha: .7), blurRadius: 90, offset: pose.shadowOffset),
              ]),
              child: top,
            ),
          ),
        ]);
      },
    );
  }
}
