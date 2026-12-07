enum IntroPhase { idle, animating, released }
class IntroState {
  const IntroState({this.index = 0, this.from = 0, this.target = 0, this.phase = IntroPhase.idle, this.reentering = false});
  final int index;
  final int from;
  final int target;
  final IntroPhase phase;
  final bool reentering;
  bool get busy => phase == IntroPhase.animating;
}
