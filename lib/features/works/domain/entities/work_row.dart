// A row of the editorial gallery on wide screens.
import 'package:equatable/equatable.dart';
import 'package:osama_marble/features/works/domain/entities/work_item.dart';

class WorkRow extends Equatable {
  const WorkRow({
    required this.items,
    required this.widthFactor,
    required this.alignToEnd,
  });

  final List<WorkItem> items;
  final double widthFactor;
  final bool alignToEnd;

  @override
  List<Object?> get props => [items, widthFactor, alignToEnd];
}
