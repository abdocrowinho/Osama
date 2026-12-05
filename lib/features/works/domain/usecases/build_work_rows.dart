// Groups the flat list into gallery rows. Wide photos stand alone, portrait
// photos pair up so the page keeps an editorial rhythm instead of a grid.
import 'package:osama_marble/features/works/domain/entities/work_item.dart';
import 'package:osama_marble/features/works/domain/entities/work_row.dart';

class BuildWorkRows {
  const BuildWorkRows();

  static const _wideThreshold = 1.2;

  List<WorkRow> call(List<WorkItem> works) {
    final rows = <WorkRow>[];
    var index = 0;
    while (index < works.length) {
      final group = _nextGroup(works, index);
      index += group.length;
      rows.add(_toRow(group, rows.length));
    }
    return rows;
  }

  List<WorkItem> _nextGroup(List<WorkItem> works, int start) {
    final first = works[start];
    if (first.aspectRatio >= _wideThreshold) return [first];
    final group = <WorkItem>[first];
    for (var i = start + 1; i < works.length && group.length < 3; i++) {
      if (works[i].aspectRatio >= _wideThreshold) break;
      group.add(works[i]);
    }
    return group;
  }

  WorkRow _toRow(List<WorkItem> group, int rowIndex) {
    final factor = switch (group.length) {
      1 => group.first.aspectRatio >= _wideThreshold ? 1.0 : 0.46,
      2 => 0.74,
      _ => 0.92,
    };
    return WorkRow(
      items: group,
      widthFactor: factor,
      alignToEnd: rowIndex.isOdd,
    );
  }
}
