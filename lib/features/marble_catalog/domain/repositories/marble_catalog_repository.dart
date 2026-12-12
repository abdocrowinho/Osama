import '../entities/marble_item.dart';
abstract interface class MarbleCatalogRepository {
  Future<({List<MarbleItem> items, String? updatedAt})> fetch({String origin = 'all', String query = '', int? limit = 10, bool persistCache = true});
  Future<({List<MarbleItem> items, String? updatedAt})?> cached();
}