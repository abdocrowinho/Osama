import 'dart:async';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:osama_marble/core/responsive/layout.dart';
import 'package:osama_marble/features/intro/intro_math.dart' show introImageCacheWidth;
import 'package:osama_marble/features/intro/intro_input_gate.dart';
import 'package:osama_marble/features/intro/intro_indicators.dart';
import 'package:osama_marble/features/intro/intro_slide.dart';
import 'package:osama_marble/features/intro/intro_slide_transition.dart';
import 'package:osama_marble/features/intro/presentation/cubit/intro_cubit.dart';
import 'package:osama_marble/features/intro/presentation/intent/intro_intent.dart';
import 'package:osama_marble/features/intro/presentation/state/intro_state.dart';

part 'intro_section_frame.dart';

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
  bool _didPrecacheImages = false;
  static const _introImages = [
    'assets/images/webp/galaxy.webp',
    'assets/images/webp/glala.webp',
    'assets/images/webp/indian_green.webp',
    'assets/images/webp/calacatta.webp',
    'assets/images/webp/honey_onyx.webp',
    'assets/images/webp/floor_polisher.webp',
  ];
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
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_didPrecacheImages) return;
    _didPrecacheImages = true;
    final cacheWidth = introImageCacheWidth(
      MediaQuery.sizeOf(context),
      MediaQuery.devicePixelRatioOf(context),
    );
    for (final asset in _introImages) {
      final provider = ResizeImage(AssetImage(asset), width: cacheWidth);
      unawaited(precacheImage(provider, context));
    }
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
    _motion.stop();
    _configureDurations(Layout.reduceMotion(context));
    _reenterAnimation = false;
    _releaseAnimation = true;
    _release.forward(from: 0).then((_) => afterRelease());
  }

  void reenterHome() {
    if (!isReleased) { _motion.stop(); _cubit.onIntent(const IntroReenterHome()); return; }
    _reenterAnimation = true;
    _configureDurations(Layout.reduceMotion(context));
    _cubit.onIntent(const IntroReenterHome());
    widget.onReentered?.call();
    widget.onReleased?.call(false);
    _release.reverse(from: 1).then((_) => _reenterAnimation = false);
  }

  void reenterLast() {
    if (!isReleased) return;
    _reenterAnimation = true;
    _configureDurations(Layout.reduceMotion(context));
    _cubit.onIntent(const IntroReenter(0));
    widget.onReleased?.call(false);
    _release.reverse(from: 1);
  }

  void _onMotionStatus(AnimationStatus status) {
    // Only "completed" ends a transition. forward(from: 0) first reports
    // "dismissed", which must not finish the transition it is starting.
    if (status == AnimationStatus.completed) {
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
    _configureDurations(Layout.reduceMotion(context));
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
    _motion.forward(from: 0);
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
    child: BlocBuilder<IntroCubit, IntroState>(builder: _buildState),
  );



}
