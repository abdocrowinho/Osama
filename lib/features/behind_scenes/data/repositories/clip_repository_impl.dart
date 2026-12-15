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

  /// Films of one piece, shown on the wall as a single item: they play in
  /// order, their lengths are added up, and the item takes the works photo he
  /// named for it. His rule is that a clip's thumbnail is a works image, never
  /// a frame taken from the film. When any film of a group is missing, that
  /// group is left as it came.
  static final _groups = <_JoinGroup>[
    _JoinGroup(
      numbers: const [1, 2, 3],
      title: 'حمام كرارة',
      poster: _worksPhoto('work_10.webp'),
    ),
    _JoinGroup(
      numbers: const [8, 9, 10],
      title: 'حوض منحوت',
      poster: _worksPhoto('work_26.webp'),
    ),
  ];

  /// A photo from the `works-photos` bucket, on the image host.
  static String _worksPhoto(String file) => MediaHosts.imageUrl(
    ApiConfig.endpoint('storage/v1/object/public/works-photos/$file')
        .toString(),
  );

  List<ClipItem> _joined(List<ClipItem> items) {
    var merged = items;
    for (final group in _groups) {
      merged = _join(merged, group);
    }
    return merged;
  }

  /// Replaces [group]'s films with one item in the place of the first of them.
  List<ClipItem> _join(List<ClipItem> items, _JoinGroup group) {
    final parts = <ClipItem>[];
    for (final number in group.numbers) {
      final match = items.where((item) => item.number == number);
      if (match.isEmpty) return items;
      parts.add(match.first);
    }
    final first = parts.first;
    return [
      for (final item in items)
        if (item.number == first.number)
          ClipItem(
            number: first.number,
            seconds: parts.fold<double>(0, (sum, part) => sum + part.seconds),
            videoUrl: first.videoUrl,
            posterUrl: group.poster,
            title: group.title,
            parts: [
              for (final part in parts)
                ClipPart(videoUrl: part.videoUrl, seconds: part.seconds),
            ],
          )
        else if (!group.numbers.contains(item.number))
          item,
    ];
  }
}

/// Films of one piece that the wall shows as a single item.
class _JoinGroup {
  const _JoinGroup({
    required this.numbers,
    required this.title,
    required this.poster,
  });

  final List<int> numbers;
  final String title;
  final String poster;
}
