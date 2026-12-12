import 'package:osama_marble/features/works/domain/entities/work_item.dart';

abstract interface class WorksRepository {
  List<WorkItem> load();
  Future<List<WorkItem>?> cached({String? type});
  Future<List<WorkItem>> fetch({
    int? limit = 10,
    bool persistCache = true,
    String? type,
  });
}
