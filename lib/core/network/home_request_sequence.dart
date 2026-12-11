import 'dart:async';

/// Serializes the three homepage data requests without coupling their repositories.
class HomeRequestSequence {
  HomeRequestSequence._();

  static final Completer<void> _worksDone = Completer<void>();
  static final Completer<void> _btsDone = Completer<void>();

  static Future<T> works<T>(Future<T> Function() request) async {
    try {
      return await request();
    } finally {
      if (!_worksDone.isCompleted) _worksDone.complete();
    }
  }

  static Future<T> bts<T>(Future<T> Function() request) async {
    await _worksDone.future;
    try {
      return await request();
    } finally {
      if (!_btsDone.isCompleted) _btsDone.complete();
    }
  }

  static Future<T> marble<T>(Future<T> Function() request) async {
    await _btsDone.future;
    return request();
  }
}
