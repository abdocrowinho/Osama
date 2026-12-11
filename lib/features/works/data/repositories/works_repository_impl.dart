// The approved photos. Titles and proportions are the real ones; the address
// of each image comes from the `works-list` function of the same Supabase
// project the marble catalogue and the behind-the-scenes clips talk to.
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:osama_marble/core/network/home_content_request.dart';
import 'package:osama_marble/features/works/data/dto/work_dto.dart';
import 'package:osama_marble/features/works/domain/entities/work_item.dart';
import 'package:osama_marble/features/works/domain/repositories/works_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The list is cached so a repeat visit paints from disk, and [fallback] keeps
/// the grid full when neither the endpoint nor the cache answers.
class WorksRepositoryImpl implements WorksRepository {
  WorksRepositoryImpl({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  static const endpoint =
      'https://pffnxgtxffjxhvocdfsw.supabase.co/functions/v1/works-list';
  static const _key = 'osama_works_v1';

  @override
  List<WorkItem> load() => fallback();

  /// The grid's floor: the photos as they were last approved, drawn from the
  /// bundled assets until the endpoint answers.
  static List<WorkItem> fallback() => _works;

  @override
  Future<List<WorkItem>?> cached() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return null;
    try {
      final works = _parse(jsonDecode(raw) as Map<String, dynamic>);
      return works.isEmpty ? null : works;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<List<WorkItem>> fetch() async {
    final payload = await HomeContentRequest.fetch();
    final section = payload['images'] as Map<String, dynamic>;
    final works = _parse(section);
    if (works.isEmpty) throw Exception('home-content returned no photos');
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(section));
    return works;
  }

  /// Original endpoint retained for standalone gallery use.
  Future<List<WorkItem>> fetchLegacy() async {
    final response = await _client.get(Uri.parse(endpoint))
        .timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) throw Exception('works-list ${response.statusCode}');
    final json = jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    final works = _parse(json);
    if (works.isEmpty) throw Exception('works-list returned no photos');
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(json));
    return works;
  }

  List<WorkItem> _parse(Map<String, dynamic> json) {
    final raw = json['items'] as List? ?? const [];
    final works = <WorkItem>[];
    for (final entry in raw) {
      if (entry is! Map) continue;
      final dto = WorkDto.fromJson(Map<String, dynamic>.from(entry));
      if (dto == null) continue;
      works.add(dto.toEntity());
    }
    return works;
  }

  static const _works = [
    WorkItem(number: 1, title: 'أرضية لوبي رخامية', aspectRatio: 1.793),
    WorkItem(number: 2, title: 'جدار رخامي بعروق دافئة', aspectRatio: 0.749),
    WorkItem(number: 3, title: 'سلم داخلي حلزوني', aspectRatio: 0.5647),
    WorkItem(number: 4, title: 'جدار رخامي بتصميم متماثل', aspectRatio: 1.335),
    WorkItem(number: 5, title: 'عمود رخامي', aspectRatio: 0.651),
    WorkItem(number: 6, title: 'حائط رخامي وخزائن', aspectRatio: 1.0),
    WorkItem(number: 14, title: 'سلم رخامي بدرابزين', aspectRatio: 1.79),
    WorkItem(number: 20, title: 'سلم حلزوني بالترافرتين', aspectRatio: 1.778),
    WorkItem(number: 15, title: 'سلم وجدار رخامي', aspectRatio: 1.758),
    WorkItem(number: 10, title: 'حمام رخامي', aspectRatio: 1152 / 864),
    WorkItem(number: 12, title: 'سطح رخامي أبيض', aspectRatio: 0.983),
    WorkItem(number: 16, title: 'صالة رخامية', aspectRatio: 1344 / 756),
    WorkItem(number: 17, title: 'واجهة منحنية بالترافرتين', aspectRatio: 0.562),
    WorkItem(number: 18, title: 'حمام رخامي بدش زجاجي', aspectRatio: 1.778),
    WorkItem(number: 19, title: 'صالة بحائط عقيق', aspectRatio: 1.778),
    WorkItem(number: 21, title: 'حائط عقيق بغرفة معيشة', aspectRatio: 1.5),
    WorkItem(number: 22, title: 'ممر رخامي', aspectRatio: 1344 / 756),
    WorkItem(number: 23, title: 'بلكونة بالترافرتين', aspectRatio: 1344 / 756),
    WorkItem(number: 24, title: 'مدفأة رخام', aspectRatio: 864 / 1152),
    WorkItem(number: 25, title: 'شلال جرانيت', aspectRatio: 1344 / 756),
    WorkItem(number: 26, title: 'حوض منحوت', aspectRatio: 864 / 1152),
  ];
}
