// Returns the works in the order they are shown: photo 1 first, then up.
import 'package:osama_marble/features/works/domain/entities/work_item.dart';
import 'package:osama_marble/features/works/domain/repositories/works_repository.dart';

class GetWorks {
  const GetWorks(this._repository);

  final WorksRepository _repository;

  /// Sorted by the photo number, so the captions run ١ ٢ ٣ down the page.
  List<WorkItem> call() => _sorted(_repository.load());

  /// The list saved from the last successful visit, when there is one.
  Future<List<WorkItem>?> cached() async {
    final works = await _repository.cached();
    return works == null ? null : _sorted(works);
  }

  /// The live list from the works endpoint.
  Future<List<WorkItem>> fetch({int? limit = 10, bool persistCache = true}) async =>
      _sorted(await _repository.fetch(limit: limit, persistCache: persistCache));

  void dispose() => _repository.dispose();

  List<WorkItem> _sorted(List<WorkItem> works) {
    final list = [...works];
    list.sort((a, b) => a.number.compareTo(b.number));
    return list;
  }
}
