// One step of the working process.
import 'package:equatable/equatable.dart';

class ProcessStep extends Equatable {
  const ProcessStep({required this.title});

  final String title;

  @override
  List<Object?> get props => [title];
}
