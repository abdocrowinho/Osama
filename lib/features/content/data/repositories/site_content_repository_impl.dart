// Texts written from the owner's own words. No prices or claims were added.
import 'package:osama_marble/features/content/domain/entities/price_item.dart';
import 'package:osama_marble/features/content/domain/entities/process_step.dart';
import 'package:osama_marble/features/content/domain/entities/service_item.dart';
import 'package:osama_marble/features/content/domain/entities/site_content.dart';
import 'package:osama_marble/features/content/domain/repositories/site_content_repository.dart';

class SiteContentRepositoryImpl implements SiteContentRepository {
  const SiteContentRepositoryImpl();

  @override
  SiteContent load() => const SiteContent(
        services: _services,
        scope: _scope,
        steps: _steps,
        prices: <PriceItem>[],
      );

  static const _services = [
    ServiceItem(
      title: 'توريد الرخام',
      description: 'اختيار الحجر المناسب لمشروعك وتوريده إلى موقع العمل.',
      photoNumber: 2,
    ),
    ServiceItem(
      title: 'تركيب الرخام',
      description: 'تركيب الرخام في الحوائط والأرضيات والسلالم والمطابخ.',
      photoNumber: 16,
    ),
    ServiceItem(
      title: 'التشطيب والتلميع',
      description: 'قص وتفصيل وتلميع، وإنهاء السطح حتى لحظة التسليم.',
      photoNumber: 4,
    ),
    ServiceItem(
      title: 'الاستشارات',
      description: 'رأي في نوع الرخام والكميات والتفاصيل قبل بدء العمل.',
      photoNumber: 3,
    ),
  ];

  static const _scope = [
    'الحوائط',
    'الأرضيات',
    'السلالم',
    'المطابخ',
    'الدفايات',
    'الشلالات',
  ];

  static const _steps = [
    ProcessStep(title: 'معاينة المكان وفهم الاحتياج'),
    ProcessStep(title: 'اختيار نوع الرخام والتفاصيل'),
    ProcessStep(title: 'التوريد والقص والتركيب'),
    ProcessStep(title: 'التشطيب والتسليم'),
  ];
}
