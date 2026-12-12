import '../entities/clip_item.dart';

abstract interface class ClipRepository {
  List<ClipItem> fallback();
  Future<List<ClipItem>?> cached();
  Future<List<ClipItem>> fetch({int? limit = 10, bool persistCache = true});
}
