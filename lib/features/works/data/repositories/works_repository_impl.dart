// The approved photos. Aspect ratios are the real image proportions.
import 'package:osama_marble/features/works/domain/entities/work_item.dart';
import 'package:osama_marble/features/works/domain/repositories/works_repository.dart';

class WorksRepositoryImpl implements WorksRepository {
  const WorksRepositoryImpl();

  @override
  List<WorkItem> load() => _works;

  static const _works = [
    WorkItem(number: 1, title: 'أرضية لوبي رخامية', aspectRatio: 1.7928),
    WorkItem(number: 2, title: 'جدار رخامي بعروق دافئة', aspectRatio: 0.7492),
    WorkItem(number: 3, title: 'سلم داخلي حلزوني', aspectRatio: 0.5627),
    WorkItem(number: 4, title: 'جدار رخامي بتصميم متماثل', aspectRatio: 1.3353),
    WorkItem(number: 5, title: 'عمود رخامي', aspectRatio: 0.6512),
    WorkItem(number: 6, title: 'حائط رخامي وخزائن', aspectRatio: 0.5598),
    WorkItem(number: 7, title: 'سطح مطبخ رخامي', aspectRatio: 0.6107),
    WorkItem(number: 14, title: 'سلم رخامي بدرابزين', aspectRatio: 1.7857),
    WorkItem(number: 8, title: 'درجات رخامية بإضاءة', aspectRatio: 0.5581),
    WorkItem(number: 9, title: 'سلم من الأسفل', aspectRatio: 0.563),
    WorkItem(number: 15, title: 'سلم وجدار رخامي', aspectRatio: 1.7578),
    WorkItem(number: 10, title: 'حمام رخامي', aspectRatio: 0.5565),
    WorkItem(number: 11, title: 'سلم من الأعلى', aspectRatio: 0.5614),
    WorkItem(number: 12, title: 'سطح رخامي أبيض', aspectRatio: 0.9847),
    WorkItem(number: 13, title: 'جدار رخامي وخزانة', aspectRatio: 0.5581),
    WorkItem(number: 16, title: 'صالة رخامية', aspectRatio: 1.7787),
  ];
}
