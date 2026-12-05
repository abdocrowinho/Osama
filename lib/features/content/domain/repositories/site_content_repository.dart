// Source of the static texts. Swap the implementation to load from a backend.
import 'package:osama_marble/features/content/domain/entities/site_content.dart';

abstract interface class SiteContentRepository {
  SiteContent load();
}
