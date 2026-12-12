import 'dart:convert';

import 'package:http/http.dart' as http;

import 'api_config.dart';
import 'web_services.dart';

class WebServicesImpl implements WebServices {
  WebServicesImpl(this._client);

  final http.Client _client;

  @override
  Future<Map<String, dynamic>> getJson(
    String path, {
    Map<String, String>? queryParameters,
  }) async {
    final response = await _client
        .get(ApiConfig.endpoint(path, queryParameters))
        .timeout(const Duration(seconds: 20));
    if (response.statusCode != 200) {
      throw HttpException(path, response.statusCode);
    }
    final decoded = jsonDecode(utf8.decode(response.bodyBytes));
    if (decoded is! Map) throw const FormatException('Expected a JSON object');
    return Map<String, dynamic>.from(decoded);
  }
}

class HttpException implements Exception {
  const HttpException(this.path, this.statusCode);

  final String path;
  final int statusCode;

  @override
  String toString() => '$path returned HTTP $statusCode';
}
