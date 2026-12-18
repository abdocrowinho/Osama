import 'dart:convert';

import 'package:osama_marble/core/network/api_config.dart';
import 'package:osama_marble/core/network/media_hosts.dart';
import 'package:osama_marble/core/network/web_services.dart';
import 'package:osama_marble/features/behind_scenes/domain/entities/clip_item.dart';
import 'package:osama_marble/features/behind_scenes/domain/repositories/clip_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ClipRepositoryImpl implements ClipRepository {
  ClipRepositoryImpl(this._webServices);

  final WebServices _webServices;
  static const _endpoint = 'functions/v1/bts-list';
  static const _groupPartEndpoint = 'functions/v1/bts-group-part';
  static const _key = 'osama_bts_clips_v2';
  static String get _base =>
      ApiConfig.endpoint('storage/v1/object/public/bts-videos').toString();

  @override
  List<ClipItem> fallback() => [
    for (var i = 1; i <= 10; i++)
      ClipItem(
        number: i,
        seconds: const <double>[22.1,18.1,22.1,22.1,22.1,22.1,22.1,40.0,20.1,20.1][i-1],
        videoUrl: '${MediaHosts.clips}/bts-${i.toString().padLeft(2,'0')}.mp4',
        posterUrl: MediaHosts.imageUrl('$_base/bts-${i.toString().padLeft(2,'0')}.jpg'),
      ),
  ];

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
      queryParameters: {
        'format': 'groups',
        if (limit != null) 'limit': '$limit',
      },
    );
    final list = _parse(json);
    if (list.isEmpty) throw Exception('bts-list returned no clips');
    if (persistCache) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, jsonEncode(json));
    }
    return list;
  }

  @override
  Future<ClipPart> fetchGroupPart({
    required String groupId,
    int? position,
    double? offsetSeconds,
  }) async {
    final json = await _webServices.getJson(
      _groupPartEndpoint,
      queryParameters: {
        'group_id': groupId,
        if (position != null) 'position': '$position',
        if (offsetSeconds != null) 'offset_seconds': '$offsetSeconds',
      },
    );
    final item = json['item'] as Map<String, dynamic>? ?? const {};
    final url = MediaHosts.clipUrl((item['clip_url'] as String?)?.trim() ?? '');
    if (url.isEmpty) throw Exception('Group part has no video URL');
    return ClipPart(
      videoUrl: url,
      seconds: (item['duration_seconds'] as num?)?.toDouble() ?? 0,
      position: (json['position'] as num?)?.toInt() ?? position ?? 1,
      isLast: json['is_last'] == true,
      offsetInPart: (json['offset_in_part'] as num?)?.toDouble() ?? 0,
      startSeconds: (json['start_seconds'] as num?)?.toDouble() ?? 0,
    );
  }

  List<ClipItem> _parse(Map<String, dynamic> json) {
    final raw = json['items'] as List? ?? const [];
    final items = <ClipItem>[];
    for (final entry in raw) {
      if (entry is! Map) continue;
      final poster = MediaHosts.imageUrl(
        (entry['poster_url'] as String?)?.trim() ?? '',
      );
      if (poster.isEmpty) continue;
      final order = (entry['sort_order'] as num?)?.toInt() ?? items.length + 1;
      final title = (entry['title_ar'] as String?)?.trim();
      final type = entry['type'] as String? ?? 'clip';
      if (type == 'group') {
        final groupId = entry['group_id'] as String? ?? entry['id'] as String?;
        final partCount = (entry['part_count'] as num?)?.toInt() ?? 0;
        if (groupId == null || partCount <= 0) continue;
        items.add(ClipItem(
          number: order,
          seconds: (entry['duration_seconds'] as num?)?.toDouble() ?? 0,
          videoUrl: '',
          posterUrl: poster,
          title: title == null || title.isEmpty ? null : title,
          groupId: groupId,
          partCount: partCount,
        ));
      } else {
        final clip = MediaHosts.clipUrl(
          (entry['clip_url'] as String?)?.trim() ?? '',
        );
        if (clip.isEmpty) continue;
        items.add(ClipItem(
          number: order,
          seconds: (entry['duration_seconds'] as num?)?.toDouble() ?? 0,
          videoUrl: clip,
          posterUrl: poster,
          title: title == null || title.isEmpty ? null : title,
        ));
      }
    }
    items.sort((a, b) => a.number.compareTo(b.number));
    return items;
  }
}
