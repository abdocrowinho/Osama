// Returns the works in the order they are shown: photo 1 first, then up.
import 'package:osama_marble/features/works/domain/entities/work_item.dart';
import 'package:osama_marble/features/works/domain/repositories/works_repository.dart';

class GetWorks {
  const GetWorks(this._repository);

  final WorksRepository _repository;

  /// Sorted by the photo number, so the captions run ١ ٢ ٣ down the page.
  List<WorkItem> call() {
    final works = [..._repository.load()];
    works.sort((a, b) => a.number.compareTo(b.number));
    return works;
  }
}
