import 'package:flutter_test/flutter_test.dart';
import 'package:osama_marble/core/network/web_services.dart';
import 'package:osama_marble/features/works/data/repositories/works_repository_impl.dart';
import 'package:osama_marble/features/works/domain/usecases/get_works.dart';
import 'package:osama_marble/features/works/domain/usecases/step_work_selection.dart';
import 'package:osama_marble/features/works/presentation/cubit/works_cubit.dart';
import 'package:osama_marble/features/works/presentation/intent/works_intent.dart';
import 'package:osama_marble/features/works/presentation/state/works_state.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('selected installation type is kept while its results load', () async {
    final services = _FakeWebServices();
    final cubit = WorksCubit(
      GetWorks(WorksRepositoryImpl(services)),
      const StepWorkSelection(),
    );
    addTearDown(cubit.close);

    await cubit.stream.firstWhere(
      (state) => state.status == WorksStatus.loaded,
    );
    cubit.onIntent(
      const WorkInstallationTypeSelected(WorksInstallationType.walls),
    );
    expect(cubit.state.selectedType, WorksInstallationType.walls);
    expect(cubit.state.status, WorksStatus.loading);

    final filtered = await cubit.stream.firstWhere(
      (state) =>
          state.selectedType == WorksInstallationType.walls &&
          state.status == WorksStatus.loaded,
    );

    expect(services.requests.last, {'limit': '10', 'type': 'WALLS'});
    expect(filtered.works.single.title, 'نتيجة الفلتر');
  });
  test('full-page filter request omits the home preview limit', () async {
    final services = _FakeWebServices();
    final cubit = WorksCubit(
      GetWorks(WorksRepositoryImpl(services)),
      const StepWorkSelection(),
      loadAll: true,
    );
    addTearDown(cubit.close);

    await cubit.stream.firstWhere(
      (state) => state.status == WorksStatus.loaded,
    );
    cubit.onIntent(
      const WorkInstallationTypeSelected(WorksInstallationType.walls),
    );
    await cubit.stream.firstWhere(
      (state) =>
          state.selectedType == WorksInstallationType.walls &&
          state.status == WorksStatus.loaded,
    );

    expect(services.requests.last, {'type': 'WALLS'});
  });

}

class _FakeWebServices implements WebServices {
  final requests = <Map<String, String>>[];

  @override
  Future<Map<String, dynamic>> getJson(
    String path, {
    Map<String, String>? queryParameters,
  }) async {
    requests.add(queryParameters ?? {});
    return {
      'count': 1,
      'items': [
        {
          'number': 1,
          'title_ar': 'نتيجة الفلتر',
          'image_url': 'https://example.com/work.jpg',
          'aspect_ratio': 1.5,
          'contain_photo': false,
          'installation_type': queryParameters?['type'] ?? 'OTHER',
        },
      ],
    };
  }
}
