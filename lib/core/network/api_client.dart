import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;

final class ApiException implements Exception {
  const ApiException(this.message);
  final String message;
  @override
  String toString() => message;
}

final class ApiClient {
  const ApiClient(
    this._client,
    this.baseUrl, {
    this.timeout = const Duration(seconds: 12),
  });
  final http.Client _client;
  final Uri baseUrl;
  final Duration timeout;

  Future<Map<String, dynamic>> getObject(String path) async {
    try {
      final response = await _client
          .get(baseUrl.resolve(path), headers: {'Accept': 'application/json'})
          .timeout(timeout);
      if (response.statusCode != 200) {
        throw ApiException('Server returned HTTP ${response.statusCode}.');
      }
      final decoded = jsonDecode(utf8.decode(response.bodyBytes));
      if (decoded is! Map<String, dynamic>) {
        throw const FormatException('Expected a JSON object');
      }
      return decoded;
    } on TimeoutException {
      throw const ApiException('The request timed out. Please try again.');
    } on http.ClientException {
      throw const ApiException(
        'Unable to reach the server. Check your connection.',
      );
    } on FormatException {
      throw const ApiException('The server returned invalid JSON.');
    }
  }
}
