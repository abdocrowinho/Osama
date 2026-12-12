import '../entities/marble_item.dart';
import '../repositories/marble_catalog_repository.dart';

class GetMarbleCatalog {
  const GetMarbleCatalog(this._repository);

  final MarbleCatalogRepository _repository;

  Future<({List<MarbleItem> items, String? updatedAt})> fetch({
    String origin = 'all',
    String query = '',
    int? limit = 10,
    bool persistCache = true,
  }) =>
      _repository.fetch(
        origin: origin,
        query: query,
        limit: limit,
        persistCache: persistCache,
      );

  Future<({List<MarbleItem> items, String? updatedAt})?> cached() =>
      _repository.cached();
}
