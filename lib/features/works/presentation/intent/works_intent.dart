// Actions the gallery can send.
import 'package:osama_marble/features/works/presentation/state/works_state.dart';

sealed class WorksIntent {
  const WorksIntent();
}

class WorksStarted extends WorksIntent {
  const WorksStarted();
}

class WorkInstallationTypeSelected extends WorksIntent {
  const WorkInstallationTypeSelected(this.type);
  final WorksInstallationType type;
}

class WorksRetryRequested extends WorksIntent {
  const WorksRetryRequested();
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
