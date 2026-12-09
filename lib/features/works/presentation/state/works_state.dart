// Gallery state: the photos to draw and which one is open in the lightbox.
import 'package:equatable/equatable.dart';
import 'package:osama_marble/features/works/domain/entities/work_item.dart';

class WorksState extends Equatable {
  const WorksState({
    this.works = const [],
    this.selectedIndex,
  });

  final List<WorkItem> works;
  final int? selectedIndex;

  WorkItem? get selected =>
      selectedIndex == null ? null : works[selectedIndex!];

  WorksState withWorks(List<WorkItem> next) => WorksState(
        works: next,
        selectedIndex: null,
      );

  WorksState withSelection(int? index) => WorksState(
        works: works,
        selectedIndex: index,
      );

  @override
  List<Object?> get props => [works, selectedIndex];
}
