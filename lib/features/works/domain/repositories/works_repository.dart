// Source of the work photos, in display order.
import 'package:osama_marble/features/works/domain/entities/work_item.dart';

abstract interface class WorksRepository {
  List<WorkItem> load();
}
