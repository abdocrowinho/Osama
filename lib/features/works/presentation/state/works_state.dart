// Gallery state: the rows to draw and which photo is open in the lightbox.
import 'package:equatable/equatable.dart';
import 'package:osama_marble/features/works/domain/entities/work_item.dart';
import 'package:osama_marble/features/works/domain/entities/work_row.dart';

class WorksState extends Equatable {
  const WorksState({
    this.works = const [],
    this.rows = const [],
    this.selectedIndex,
  });

  final List<WorkItem> works;
  final List<WorkRow> rows;
  final int? selectedIndex;

  WorkItem? get selected =>
      selectedIndex == null ? null : works[selectedIndex!];

  WorksState withSelection(int? index) => WorksState(
        works: works,
        rows: rows,
        selectedIndex: index,
      );

  @override
  List<Object?> get props => [works, rows, selectedIndex];
}
