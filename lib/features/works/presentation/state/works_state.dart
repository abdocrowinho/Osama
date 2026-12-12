// Gallery state: the photos, active filter, and current request status.
import 'package:equatable/equatable.dart';
import 'package:osama_marble/features/works/domain/entities/work_item.dart';

enum WorksInstallationType {
  all,
  walls,
  stairs,
  bathrooms,
  fireplaces,
  waterfalls,
  other,
}

extension WorksInstallationTypeValue on WorksInstallationType {
  String? get apiValue {
    switch (this) {
      case WorksInstallationType.all:
        return null;
      case WorksInstallationType.walls:
        return 'WALLS';
      case WorksInstallationType.stairs:
        return 'STAIRS';
      case WorksInstallationType.bathrooms:
        return 'BATHROOMS';
      case WorksInstallationType.fireplaces:
        return 'FIREPLACES';
      case WorksInstallationType.waterfalls:
        return 'WATERFALLS';
      case WorksInstallationType.other:
        return 'OTHER';
    }
  }
}

enum WorksStatus { initial, loading, loaded, error }

class WorksState extends Equatable {
  const WorksState({
    this.works = const [],
    this.selectedIndex,
    this.selectedType = WorksInstallationType.all,
    this.status = WorksStatus.initial,
    this.error,
  });

  final List<WorkItem> works;
  final int? selectedIndex;
  final WorksInstallationType selectedType;
  final WorksStatus status;
  final String? error;

  bool get isLoading => status == WorksStatus.loading;

  WorkItem? get selected =>
      selectedIndex == null ? null : works[selectedIndex!];

  WorksState copyWith({
    List<WorkItem>? works,
    int? selectedIndex,
    bool clearSelection = false,
    WorksInstallationType? selectedType,
    WorksStatus? status,
    String? error,
    bool clearError = false,
  }) =>
      WorksState(
        works: works ?? this.works,
        selectedIndex: clearSelection ? null : selectedIndex ?? this.selectedIndex,
        selectedType: selectedType ?? this.selectedType,
        status: status ?? this.status,
        error: clearError ? null : error ?? this.error,
      );

  WorksState withWorks(List<WorkItem> next) => copyWith(
        works: next,
        clearSelection: true,
        status: WorksStatus.loaded,
        clearError: true,
      );

  WorksState withSelection(int? index) => copyWith(
        selectedIndex: index,
        clearSelection: index == null,
      );

  @override
  List<Object?> get props => [
        works,
        selectedIndex,
        selectedType,
        status,
        error,
      ];
}
