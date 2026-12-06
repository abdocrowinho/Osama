import '../entities/marble_item.dart';
abstract interface class MarbleCatalogRepository {
  Future<({List<MarbleItem> items, String? updatedAt})> fetch({String origin, String query});
  Future<({List<MarbleItem> items, String? updatedAt})?> cached();
}