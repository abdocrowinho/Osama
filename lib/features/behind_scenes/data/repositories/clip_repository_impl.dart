import 'dart:convert';

import 'package:osama_marble/core/network/api_config.dart';
import 'package:osama_marble/core/network/media_hosts.dart';
import 'package:osama_marble/core/network/web_services.dart';
import 'package:osama_marble/features/behind_scenes/domain/entities/clip_item.dart';
import 'package:osama_marble/features/behind_scenes/domain/entities/clip_names.dart';
import 'package:osama_marble/features/behind_scenes/domain/repositories/clip_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ClipRepositoryImpl implements ClipRepository {
  ClipRepositoryImpl(this._webServices);

  final WebServices _webServices;
  static const _endpoint = 'functions/v1/bts-list';
  static const _key = 'osama_bts_clips_v1';
  static String get _base =>
      ApiConfig.endpoint('storage/v1/object/public/bts-videos').toString();

  @override
  List<ClipItem> fallback() => _joined([
    ClipItem(number: 1, seconds: 22.1, videoUrl: '${MediaHosts.clips}/bts-01.mp4', posterUrl: MediaHosts.imageUrl('$_base/bts-01.jpg'), title: ClipNames.of(1)),
    ClipItem(number: 2, seconds: 18.1, videoUrl: '${MediaHosts.clips}/bts-02.mp4', posterUrl: MediaHosts.imageUrl('$_base/bts-02.jpg'), title: ClipNames.of(2)),
    ClipItem(number: 3, seconds: 22.1, videoUrl: '${MediaHosts.clips}/bts-03.mp4', posterUrl: MediaHosts.imageUrl('$_base/bts-03.jpg'), title: ClipNames.of(3)),
    ClipItem(number: 4, seconds: 22.1, videoUrl: '${MediaHosts.clips}/bts-04.mp4', posterUrl: MediaHosts.imageUrl('$_base/bts-04.jpg'), title: ClipNames.of(4)),
    ClipItem(number: 5, seconds: 22.1, videoUrl: '${MediaHosts.clips}/bts-05.mp4', posterUrl: MediaHosts.imageUrl('$_base/bts-05.jpg'), title: ClipNames.of(5)),
    ClipItem(number: 6, seconds: 22.1, videoUrl: '${MediaHosts.clips}/bts-06.mp4', posterUrl: MediaHosts.imageUrl('$_base/bts-06.jpg'), title: ClipNames.of(6)),
    ClipItem(number: 7, seconds: 22.1, videoUrl: '${MediaHosts.clips}/bts-07.mp4', posterUrl: MediaHosts.imageUrl('$_base/bts-07.jpg'), title: ClipNames.of(7)),
    ClipItem(number: 8, seconds: 40, videoUrl: '${MediaHosts.clips}/bts-08.mp4', posterUrl: MediaHosts.imageUrl('$_base/bts-08.jpg'), title: ClipNames.of(8)),
    ClipItem(number: 9, seconds: 20.1, videoUrl: '${MediaHosts.clips}/bts-09.mp4', posterUrl: MediaHosts.imageUrl('$_base/bts-09.jpg'), title: ClipNames.of(9)),
    ClipItem(number: 10, seconds: 20.1, videoUrl: '${MediaHosts.clips}/bts-10.mp4', posterUrl: MediaHosts.imageUrl('$_base/bts-10.jpg'), title: ClipNames.of(10)),
  ]);

  @override
  Future<List<ClipItem>?> cached() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return null;
    try {
      final list = _parse(jsonDecode(raw) as Map<String, dynamic>);
      return list.isEmpty ? null : list;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<List<ClipItem>> fetch({
    int? limit = 10,
    bool persistCache = true,
  }) async {
    final json = await _webServices.getJson(
      _endpoint,
      queryParameters: {if (limit != null) 'limit': '$limit'},
    );
    final list = _parse(json);
    if (list.isEmpty) throw Exception('bts-list returned no clips');
    if (persistCache) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, jsonEncode(json));
    }
    return limit == null ? list : list.take(limit).toList();
  }

  List<ClipItem> _parse(Map<String, dynamic> json) {
    final raw = json['items'] as List? ?? const [];
    final items = <ClipItem>[];
    for (final entry in raw) {
      if (entry is! Map) continue;
      final clip = MediaHosts.clipUrl((entry['clip_url'] as String?)?.trim() ?? '');
      final poster = MediaHosts.imageUrl((entry['poster_url'] as String?)?.trim() ?? '');
      if (clip.isEmpty || poster.isEmpty) continue;
      final order = (entry['sort_order'] as num?)?.toInt() ?? items.length + 1;
      final title = (entry['title_ar'] as String?)?.trim();
      items.add(ClipItem(
        number: order,
        seconds: (entry['duration_seconds'] as num?)?.toDouble() ?? 0,
        videoUrl: clip,
        posterUrl: poster,
        title: title == null || title.isEmpty ? ClipNames.of(order) : title,
      ));
    }
    items.sort((a, b) => a.number.compareTo(b.number));
    return _joined(items);
  }

  /// Clips 1, 2 and 3 are one bathroom: they show as a single item that plays
  /// them in order, with the three lengths added up. When any of the three is
  /// missing the list is left as it came.
  static const _joinedTitle = 'حمام كرارة';
  static const _joinedNumbers = [1, 2, 3];

  /// The works photo that stands for the joined bathroom. His rule is that a
  /// clip's thumbnail is a works image he named, never a frame from the film.
  static final _joinedPoster = MediaHosts.imageUrl(
    ApiConfig.endpoint('storage/v1/object/public/works-photos/work_10.webp')
        .toString(),
  );

  List<ClipItem> _joined(List<ClipItem> items) {
    final parts = <ClipItem>[];
    for (final number in _joinedNumbers) {
      final match = items.where((item) => item.number == number);
      if (match.isEmpty) return items;
      parts.add(match.first);
    }
    final merged = ClipItem(
      number: parts.first.number,
      seconds: parts.fold<double>(0, (sum, item) => sum + item.seconds),
      videoUrl: parts.first.videoUrl,
      posterUrl: _joinedPoster,
      title: _joinedTitle,
      parts: [
        for (final item in parts)
          ClipPart(videoUrl: item.videoUrl, seconds: item.seconds),
      ],
    );
    return [
      merged,
      ...items.where((item) => !_joinedNumbers.contains(item.number)),
    ];
  }
}
