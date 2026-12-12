import '../entities/clip_item.dart';
import '../repositories/clip_repository.dart';

class GetClips {
  const GetClips(this._repository);

  final ClipRepository _repository;

  List<ClipItem> fallback() => _repository.fallback();

  Future<List<ClipItem>?> cached() => _repository.cached();

  Future<List<ClipItem>> fetch({
    int? limit = 10,
    bool persistCache = true,
  }) =>
      _repository.fetch(limit: limit, persistCache: persistCache);
}
