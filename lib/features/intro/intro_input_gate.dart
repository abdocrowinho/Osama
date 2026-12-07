import 'dart:async';

class IntroInputGate {
  bool _armed = true;
  Timer? _timer;

  bool consume(double delta, {required bool busy}) {
    _timer?.cancel();
    _timer = Timer(const Duration(milliseconds: 170), () => _armed = true);
    if (delta.abs() <= 6 || !_armed || busy) return false;
    _armed = false;
    return true;
  }

  void dispose() => _timer?.cancel();
}
