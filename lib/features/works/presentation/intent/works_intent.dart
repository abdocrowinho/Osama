// Actions the gallery can send.
sealed class WorksIntent {
  const WorksIntent();
}

class WorksStarted extends WorksIntent {
  const WorksStarted();
}

class WorkOpened extends WorksIntent {
  const WorkOpened(this.number);
  final int number;
}

class WorkClosed extends WorksIntent {
  const WorkClosed();
}

class WorkStepped extends WorksIntent {
  const WorkStepped(this.delta);
  final int delta;
}
