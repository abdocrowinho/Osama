import '../entities/marble_item.dart';
abstract interface class MarbleCatalogRepository {
  Future<({List<MarbleItem> items, String? updatedAt})> fetch({String origin = 'all', String query = '', int? limit = 10, bool persistCache = true});
  void dispose();
  Future<({List<MarbleItem> items, String? updatedAt})?> cached();
}