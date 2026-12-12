abstract interface class WebServices {
  Future<Map<String, dynamic>> getJson(
    String path, {
    Map<String, String>? queryParameters,
  });
}
