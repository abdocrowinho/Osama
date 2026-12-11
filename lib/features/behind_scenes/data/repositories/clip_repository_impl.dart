import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:osama_marble/core/network/home_content_request.dart';
import 'package:osama_marble/features/behind_scenes/domain/entities/clip_item.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The behind-the-scenes clips, read from the `bts-list` function of the same
/// Supabase project the marble catalogue talks to.
///
/// The list is cached so a repeat visit paints from disk, and [fallback] keeps
/// the section full when neither the endpoint nor the cache answers.
class ClipRepositoryImpl {
  ClipRepositoryImpl({http.Client? client}) : client = client ?? http.Client();

  final http.Client client;

  static const endpoint =
      'https://pffnxgtxffjxhvocdfsw.supabase.co/functions/v1/bts-list';
  static const _key = 'osama_bts_clips_v1';

  /// Where the clips are served from. The endpoint still names the previous
  /// host, so every clip URL is pointed here on the way in.
  static const mediaHost = 'https://osama-media-v2.pages.dev';

  static const _mediaHosts = <String>[
    'https://osama-media-v2.pages.dev',
    'https://osama-media.pages.dev',
  ];

  /// Rewrites a clip URL onto [mediaHost]; other hosts are left alone.
  static String onMediaHost(String url) {
    for (final host in _mediaHosts) {
      if (url.startsWith(host)) return mediaHost + url.substring(host.length);
    }
    return url;
  }

  /// The ten clips as last cut: the section's floor, used before the endpoint
  /// answers and if it never does.
  static List<ClipItem> fallback() => const [
        ClipItem(number: 1, seconds: 22.1, videoUrl: '$_base/bts-01.mp4', posterUrl: '$_base/bts-01.jpg'),
        ClipItem(number: 2, seconds: 18.1, videoUrl: '$_base/bts-02.mp4', posterUrl: '$_base/bts-02.jpg'),
        ClipItem(number: 3, seconds: 22.1, videoUrl: '$_base/bts-03.mp4', posterUrl: '$_base/bts-03.jpg'),
        ClipItem(number: 4, seconds: 22.1, videoUrl: '$_base/bts-04.mp4', posterUrl: '$_base/bts-04.jpg'),
        ClipItem(number: 5, seconds: 22.1, videoUrl: '$_base/bts-05.mp4', posterUrl: '$_base/bts-05.jpg'),
        ClipItem(number: 6, seconds: 22.1, videoUrl: '$_base/bts-06.mp4', posterUrl: '$_base/bts-06.jpg'),
        ClipItem(number: 7, seconds: 22.1, videoUrl: '$_base/bts-07.mp4', posterUrl: '$_base/bts-07.jpg'),
        ClipItem(number: 8, seconds: 40.0, videoUrl: '$_base/bts-08.mp4', posterUrl: '$_base/bts-08.jpg'),
        ClipItem(number: 9, seconds: 20.1, videoUrl: '$_base/bts-09.mp4', posterUrl: '$_base/bts-09.jpg'),
        ClipItem(number: 10, seconds: 20.1, videoUrl: '$_base/bts-10.mp4', posterUrl: '$_base/bts-10.jpg'),
      ];

  static const _base =
      'https://pffnxgtxffjxhvocdfsw.supabase.co/storage/v1/object/public/bts-videos';

  /// The last list the endpoint gave us, or null if it never answered.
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

  /// Throws when the endpoint cannot be reached; the caller keeps whatever it
  /// was already showing.
  Future<List<ClipItem>> fetch() async {
    final payload = await HomeContentRequest.fetch();
    final section = payload['videos'] as Map<String, dynamic>;
    final list = _parse(section);
    if (list.isEmpty) throw Exception('home-content returned no clips');
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(section));
    return list;
  }

  /// Original endpoint retained for the dedicated behind-the-scenes page.
  Future<List<ClipItem>> fetchLegacy() async {
    final response = await client.get(Uri.parse(endpoint))
        .timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) throw Exception('bts-list ${response.statusCode}');
    final json = jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    final list = _parse(json);
    if (list.isEmpty) throw Exception('bts-list returned no clips');
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(json));
    return list;
  }

  List<ClipItem> _parse(Map<String, dynamic> json) {
    final raw = json['items'] as List? ?? const [];
    final items = <ClipItem>[];
    for (final entry in raw) {
      if (entry is! Map) continue;
      final clip = onMediaHost((entry['clip_url'] as String?)?.trim() ?? '');
      final poster = (entry['poster_url'] as String?)?.trim() ?? '';
      if (clip.isEmpty || poster.isEmpty) continue;
      final order = (entry['sort_order'] as num?)?.toInt() ?? items.length + 1;
      final title = (entry['title_ar'] as String?)?.trim();
      items.add(
        ClipItem(
          number: order,
          seconds: (entry['duration_seconds'] as num?)?.toDouble() ?? 0,
          videoUrl: clip,
          posterUrl: poster,
          title: title == null || title.isEmpty ? null : title,
        ),
      );
    }
    items.sort((a, b) => a.number.compareTo(b.number));
    return items;
  }
}
