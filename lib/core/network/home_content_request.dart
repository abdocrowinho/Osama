import 'dart:convert';

import 'package:http/http.dart' as http;

/// One in-flight homepage request shared by the three content repositories.
/// The legacy endpoints remain available in their original repositories.
class HomeContentRequest {
  HomeContentRequest._();

  static const endpoint =
      'https://pffnxgtxffjxhvocdfsw.supabase.co/functions/v1/home-content';

  static Future<Map<String, dynamic>>? _pending;

  static Future<Map<String, dynamic>> fetch({http.Client? client}) {
    return _pending ??= _request(client ?? http.Client());
  }

  static Future<Map<String, dynamic>> _request(http.Client client) async {
    try {
      final response = await client
          .get(Uri.parse(endpoint))
          .timeout(const Duration(seconds: 20));
      if (response.statusCode != 200) {
        throw Exception('home-content ${response.statusCode}');
      }
      return jsonDecode(utf8.decode(response.bodyBytes))
          as Map<String, dynamic>;
    } catch (_) {
      _pending = null;
      rethrow;
    }
  }
}
