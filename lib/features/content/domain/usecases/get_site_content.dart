// Returns the site content for the cubit.
import 'package:osama_marble/features/content/domain/entities/site_content.dart';
import 'package:osama_marble/features/content/domain/repositories/site_content_repository.dart';

class GetSiteContent {
  const GetSiteContent(this._repository);

  final SiteContentRepository _repository;

  SiteContent call() => _repository.load();
}
