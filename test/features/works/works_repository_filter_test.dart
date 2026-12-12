import 'package:flutter_test/flutter_test.dart';
import 'package:osama_marble/core/network/web_services.dart';
import 'package:osama_marble/features/works/data/repositories/works_repository_impl.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('sends the selected installation type to works-list', () async {
    final services = _FakeWebServices();
    final repository = WorksRepositoryImpl(services);

    await repository.fetch(type: 'STAIRS', limit: null, persistCache: false);

    expect(services.path, 'functions/v1/works-list');
    expect(services.queryParameters, {'type': 'STAIRS'});
  });

  test('omits type for all works and keeps the existing limit parameter', () async {
    final services = _FakeWebServices();
    final repository = WorksRepositoryImpl(services);

    await repository.fetch(type: null, limit: 10, persistCache: false);

    expect(services.queryParameters, {'limit': '10'});
  });

  test('stores each installation filter in its own cache entry', () async {
    final services = _FakeWebServices();
    final repository = WorksRepositoryImpl(services);

    await repository.fetch(type: 'WALLS');
    final preferences = await SharedPreferences.getInstance();

    expect(preferences.getString('osama_works_v1:WALLS'), isNotNull);
    expect(preferences.getString('osama_works_v1'), isNull);
  });
}

class _FakeWebServices implements WebServices {
  String? path;
  Map<String, String>? queryParameters;

  @override
  Future<Map<String, dynamic>> getJson(
    String path, {
    Map<String, String>? queryParameters,
  }) async {
    this.path = path;
    this.queryParameters = queryParameters;
    return {
      'count': 1,
      'items': [
        {
          'id': 'work-1',
          'sort_order': 1,
          'number': 1,
          'title_ar': 'جدار رخامي',
          'image_url':
              'https://pffnxgtxffjxhvocdfsw.supabase.co/storage/v1/object/public/works/1.jpg',
          'aspect_ratio': 1.5,
          'contain_photo': false,
          'installation_type': 'WALLS',
        },
      ],
    };
  }
}
