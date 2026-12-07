import 'package:osama_marble/features/intro/presentation/state/intro_state.dart';

bool isSlideLive({
  required int index,
  required IntroState state,
  required double progress,
}) {
  final moving = state.busy && state.target < 8 && state.from != state.target;
  if (!moving) return index == state.index;
  final forward = state.target > state.from;
  if (index == state.from) return forward ? progress < .45 : progress > .55;
  if (index == state.target) return forward ? progress > .55 : progress < .45;
  return false;
}
