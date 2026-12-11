import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:osama_marble/core/network/home_content_request.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../domain/entities/marble_item.dart';
import '../../domain/repositories/marble_catalog_repository.dart';
class MarbleCatalogRepositoryImpl implements MarbleCatalogRepository {
  static const _url = 'https://pffnxgtxffjxhvocdfsw.supabase.co/functions/v1/marble-list';
  static const _key = 'osama_marble_catalog_cache_v1';
  final http.Client client;
  MarbleCatalogRepositoryImpl({http.Client? client}) : client = client ?? http.Client();
  @override Future<({List<MarbleItem> items, String? updatedAt})> fetch({String origin = 'all', String query = ''}) async {
    if (origin != 'all' || query.trim().isNotEmpty) {
      return fetchLegacy(origin: origin, query: query);
    }
    final payload = await HomeContentRequest.fetch();
    final section = payload['marble_types'] as Map<String, dynamic>;
    final raw = section['items'] as List? ?? const [];
    final items = raw.map((e) => MarbleItem.fromJson(e as Map<String, dynamic>)).toList();
    if (items.isEmpty) throw Exception('home-content returned no marble types');
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode({'items': raw, 'data_updated_at': null}));
    return (items: items, updatedAt: null);
  }

  /// Original filtered endpoint retained for catalogue interactions and reuse.
  Future<({List<MarbleItem> items, String? updatedAt})> fetchLegacy({String origin = 'all', String query = ''}) async {
    final uri = Uri.parse(_url).replace(queryParameters: {if (origin != 'all') 'origin': origin, if (query.trim().isNotEmpty) 'q': query.trim()});
    final response = await client.get(uri).timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) throw Exception('تعذر تحميل الكتالوج');
    final json = jsonDecode(utf8.decode(response.bodyBytes)) as Map<String, dynamic>;
    final items = (json['items'] as List? ?? const []).map((e) => MarbleItem.fromJson(e as Map<String, dynamic>)).toList();
    final updated = json['data_updated_at'] as String?;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode({'items': json['items'] ?? [], 'data_updated_at': updated}));
    return (items: items, updatedAt: updated);
  }
  @override Future<({List<MarbleItem> items, String? updatedAt})?> cached() async {
    final prefs = await SharedPreferences.getInstance(); final raw = prefs.getString(_key); if (raw == null) return null;
    try { final json = jsonDecode(raw) as Map<String, dynamic>; return (items: (json['items'] as List? ?? const []).map((e) => MarbleItem.fromJson(e as Map<String, dynamic>)).toList(), updatedAt: json['data_updated_at'] as String?); } catch (_) { return null; }
  }
}