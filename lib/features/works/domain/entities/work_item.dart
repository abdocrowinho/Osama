// One finished-work photo. Titles describe what is visible, nothing more.
import 'package:equatable/equatable.dart';

class WorkItem extends Equatable {
  const WorkItem({
    required this.number,
    required this.title,
    required this.aspectRatio,
  });

  final int number;
  final String title;
  final double aspectRatio;

  @override
  List<Object?> get props => [number, title, aspectRatio];
}
