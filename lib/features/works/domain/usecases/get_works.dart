// Returns the works in the order they are shown.
import 'package:osama_marble/features/works/domain/entities/work_item.dart';
import 'package:osama_marble/features/works/domain/repositories/works_repository.dart';

class GetWorks {
  const GetWorks(this._repository);

  final WorksRepository _repository;

  List<WorkItem> call() => _repository.load();
}
