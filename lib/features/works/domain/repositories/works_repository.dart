// Source of the work photos, in display order.
import 'package:osama_marble/features/works/domain/entities/work_item.dart';

abstract interface class WorksRepository {
  /// What the grid can draw straight away: the bundled list, no network.
  List<WorkItem> load();

  /// The last list the endpoint gave us, or null if it never answered.
  Future<List<WorkItem>?> cached();

  /// Throws when the endpoint cannot be reached; the caller keeps whatever it
  /// was already showing.
  Future<List<WorkItem>> fetch({int? limit = 10, bool persistCache = true});

  void dispose();
}
