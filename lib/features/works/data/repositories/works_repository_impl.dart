// The approved photos. Aspect ratios are the real image proportions.
import 'package:osama_marble/features/works/domain/entities/work_item.dart';
import 'package:osama_marble/features/works/domain/repositories/works_repository.dart';

class WorksRepositoryImpl implements WorksRepository {
  const WorksRepositoryImpl();

  @override
  List<WorkItem> load() => _works;

  static const _works = [
    WorkItem(number: 1, title: 'أرضية لوبي رخامية', aspectRatio: 1.793),
    WorkItem(number: 2, title: 'جدار رخامي بعروق دافئة', aspectRatio: 0.749),
    WorkItem(number: 3, title: 'سلم داخلي حلزوني', aspectRatio: 0.5647),
    WorkItem(number: 4, title: 'جدار رخامي بتصميم متماثل', aspectRatio: 1.335),
    WorkItem(number: 5, title: 'عمود رخامي', aspectRatio: 0.651),
    WorkItem(number: 6, title: 'حائط رخامي وخزائن', aspectRatio: 1.0),
    WorkItem(number: 14, title: 'سلم رخامي بدرابزين', aspectRatio: 1.79),
    WorkItem(number: 8, title: 'درجات رخامية بإضاءة', aspectRatio: 0.557),
    WorkItem(number: 20, title: 'سلم حلزوني بالترافرتين', aspectRatio: 1.778),
    WorkItem(number: 15, title: 'سلم وجدار رخامي', aspectRatio: 1.758),
    WorkItem(number: 10, title: 'حمام رخامي', aspectRatio: 1152 / 864),
    WorkItem(number: 12, title: 'سطح رخامي أبيض', aspectRatio: 0.983),
    WorkItem(number: 16, title: 'صالة رخامية', aspectRatio: 1344 / 756),
    WorkItem(number: 17, title: 'واجهة منحنية بالترافرتين', aspectRatio: 0.562),
    WorkItem(number: 18, title: 'حمام رخامي بدش زجاجي', aspectRatio: 1.778),
    WorkItem(number: 19, title: 'صالة بحائط عقيق', aspectRatio: 1.778),
    WorkItem(number: 21, title: 'حائط عقيق بغرفة معيشة', aspectRatio: 1.5),
    WorkItem(number: 22, title: 'ممر رخامي', aspectRatio: 1344 / 756),
    WorkItem(number: 23, title: 'بلكونة بالترافرتين', aspectRatio: 1344 / 756),
    WorkItem(number: 24, title: 'مدفأة رخام', aspectRatio: 864 / 1152),
    WorkItem(number: 25, title: 'شلال جرانيت', aspectRatio: 1344 / 756),
    WorkItem(number: 26, title: 'حوض منحوت', aspectRatio: 864 / 1152),
  ];
}
