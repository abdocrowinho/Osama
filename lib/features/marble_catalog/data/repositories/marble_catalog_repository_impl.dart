import 'dart:convert';

import 'package:osama_marble/core/network/web_services.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../domain/entities/marble_item.dart';
import '../../domain/repositories/marble_catalog_repository.dart';

class MarbleCatalogRepositoryImpl implements MarbleCatalogRepository {
  MarbleCatalogRepositoryImpl(this._webServices);

  final WebServices _webServices;
  static const _endpoint = 'functions/v1/marble-list';
  static const _key = 'osama_marble_catalog_cache_v1';

  @override
  Future<({List<MarbleItem> items, String? updatedAt})> fetch({
    String origin = 'all',
    String query = '',
    int? limit = 10,
    bool persistCache = true,
  }) async {
    final json = await _webServices.getJson(
      _endpoint,
      queryParameters: {
        if (limit != null) 'limit': '$limit',
        if (origin != 'all') 'origin': origin,
        if (query.trim().isNotEmpty) 'q': query.trim(),
      },
    );
    final items = (json['items'] as List? ?? const [])
        .whereType<Map>()
        .map((entry) => MarbleItem.fromJson(Map<String, dynamic>.from(entry)))
        .toList();
    final updated = json['data_updated_at'] as String?;
    if (persistCache) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, jsonEncode({
        'items': json['items'] ?? [],
        'data_updated_at': updated,
      }));
    }
    return (
      items: limit == null ? items : items.take(limit).toList(),
      updatedAt: updated,
    );
  }

  @override
  Future<({List<MarbleItem> items, String? updatedAt})?> cached() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return null;
    try {
      final json = jsonDecode(raw) as Map<String, dynamic>;
      return (
        items: (json['items'] as List? ?? const [])
            .whereType<Map>()
            .map((entry) => MarbleItem.fromJson(
                  Map<String, dynamic>.from(entry),
                ))
            .toList(),
        updatedAt: json['data_updated_at'] as String?,
      );
    } catch (_) {
      return null;
    }
  }
}
