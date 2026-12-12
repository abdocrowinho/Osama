import 'package:osama_marble/features/works/domain/entities/work_item.dart';
import 'package:osama_marble/features/works/domain/repositories/works_repository.dart';

class GetWorks {
  const GetWorks(this._repository);

  final WorksRepository _repository;

  List<WorkItem> call() => _sorted(_repository.load());

  Future<List<WorkItem>?> cached({String? type}) async {
    final works = await _repository.cached(type: type);
    return works == null ? null : _sorted(works);
  }

  Future<List<WorkItem>> fetch({
    int? limit = 10,
    bool persistCache = true,
    String? type,
  }) async =>
      _sorted(await _repository.fetch(
        limit: limit,
        persistCache: persistCache,
        type: type,
      ));

  List<WorkItem> _sorted(List<WorkItem> works) {
    final list = [...works];
    list.sort((a, b) => a.number.compareTo(b.number));
    return list;
  }
}
