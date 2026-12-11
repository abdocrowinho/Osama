import 'dart:async';

/// Serializes homepage data requests around the intro lifecycle.
class HomeRequestSequence {
  HomeRequestSequence._();

  static final Completer<void> _introDone = Completer<void>();
  static final Completer<void> _worksDone = Completer<void>();
  static final Completer<void> _btsDone = Completer<void>();

  /// Called once the intro's release animation has actually completed.
  static void introFinished() {
    if (!_introDone.isCompleted) _introDone.complete();
  }

  static Future<T> works<T>(Future<T> Function() request) async {
    try {
      return await request();
    } finally {
      if (!_worksDone.isCompleted) _worksDone.complete();
    }
  }

  /// BTS starts only after both the intro and the first request are complete.
  static Future<T> bts<T>(Future<T> Function() request) async {
    await Future.wait([_introDone.future, _worksDone.future]);
    try {
      return await request();
    } finally {
      if (!_btsDone.isCompleted) _btsDone.complete();
    }
  }

  /// Marble catalog starts only after the BTS request has completed.
  static Future<T> marble<T>(Future<T> Function() request) async {
    await _btsDone.future;
    return request();
  }
}
