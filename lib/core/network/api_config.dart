/// Runtime API configuration. The URL is public in Flutter Web builds.
class ApiConfig {
  ApiConfig._();

  static const baseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'https://pffnxgtxffjxhvocdfsw.supabase.co',
  );

  static Uri endpoint(String path, [Map<String, String>? query]) {
    final normalized = path.startsWith('/') ? path.substring(1) : path;
    final root = baseUrl.endsWith('/') ? baseUrl.substring(0, baseUrl.length - 1) : baseUrl;
    return Uri.parse('$root/$normalized').replace(
      queryParameters: query == null || query.isEmpty ? null : query,
    );
  }
}
