// Registers every dependency in one explicit place (get_it).
import 'package:get_it/get_it.dart';
import 'package:http/http.dart' as http;
import 'package:osama_marble/core/network/web_services.dart';
import 'package:osama_marble/core/network/web_services_impl.dart';
import 'package:osama_marble/core/storage/shared_theme_store.dart';
import 'package:osama_marble/core/storage/theme_store.dart';
import 'package:osama_marble/features/behind_scenes/data/repositories/clip_repository_impl.dart';
import 'package:osama_marble/features/behind_scenes/domain/repositories/clip_repository.dart';
import 'package:osama_marble/features/behind_scenes/domain/usecases/get_clips.dart';
import 'package:osama_marble/features/contact/data/repositories/contact_repository_impl.dart';
import 'package:osama_marble/features/contact/domain/repositories/contact_repository.dart';
import 'package:osama_marble/features/contact/domain/usecases/build_contact_uri.dart';
import 'package:osama_marble/features/contact/domain/usecases/get_contact_info.dart';
import 'package:osama_marble/features/contact/domain/usecases/validate_contact_form.dart';
import 'package:osama_marble/features/contact/presentation/cubit/contact_cubit.dart';
import 'package:osama_marble/features/content/data/repositories/site_content_repository_impl.dart';
import 'package:osama_marble/features/content/domain/repositories/site_content_repository.dart';
import 'package:osama_marble/features/content/domain/usecases/get_site_content.dart';
import 'package:osama_marble/features/content/presentation/cubit/content_cubit.dart';
import 'package:osama_marble/features/marble_catalog/data/repositories/marble_catalog_repository_impl.dart';
import 'package:osama_marble/features/marble_catalog/domain/repositories/marble_catalog_repository.dart';
import 'package:osama_marble/features/marble_catalog/domain/usecases/get_marble_catalog.dart';
import 'package:osama_marble/features/marble_catalog/presentation/cubit/marble_catalog_cubit.dart';
import 'package:osama_marble/features/shell/presentation/cubit/shell_cubit.dart';
import 'package:osama_marble/features/works/data/repositories/works_repository_impl.dart';
import 'package:osama_marble/features/works/domain/repositories/works_repository.dart';
import 'package:osama_marble/features/works/domain/usecases/get_works.dart';
import 'package:osama_marble/features/works/domain/usecases/step_work_selection.dart';
import 'package:osama_marble/features/works/presentation/cubit/works_cubit.dart';

final serviceLocator = GetIt.instance;

void configureDependencies() {
  serviceLocator
    ..registerLazySingleton<http.Client>(() => http.Client())
    ..registerLazySingleton<WebServices>(
      () => WebServicesImpl(serviceLocator()),
    )
    ..registerLazySingleton<SiteContentRepository>(
      () => const SiteContentRepositoryImpl(),
    )
    ..registerLazySingleton<WorksRepository>(
      () => WorksRepositoryImpl(serviceLocator()),
    )
    ..registerLazySingleton<MarbleCatalogRepository>(
      () => MarbleCatalogRepositoryImpl(serviceLocator()),
    )
    ..registerLazySingleton<ClipRepository>(
      () => ClipRepositoryImpl(serviceLocator()),
    )
    ..registerLazySingleton<ThemeStore>(() => const SharedThemeStore())
    ..registerLazySingleton<ContactRepository>(
      () => const ContactRepositoryImpl(),
    )
    ..registerFactory(() => GetSiteContent(serviceLocator()))
    ..registerFactory(() => GetWorks(serviceLocator()))
    ..registerFactory(() => GetClips(serviceLocator()))
    ..registerFactory(() => GetMarbleCatalog(serviceLocator()))
    ..registerFactory(() => GetContactInfo(serviceLocator()))
    ..registerFactory(() => const StepWorkSelection())
    ..registerFactory(() => const ValidateContactForm())
    ..registerFactory(() => const BuildContactUri())
    ..registerFactory(() => ShellCubit(serviceLocator()))
    ..registerFactory(() => ContentCubit(serviceLocator()))
    ..registerFactory(() => WorksCubit(serviceLocator(), serviceLocator()))
    ..registerFactory(() => MarbleCatalogCubit(serviceLocator()))
    ..registerFactory(() => ContactCubit(
        serviceLocator(), serviceLocator(), serviceLocator()));
}
