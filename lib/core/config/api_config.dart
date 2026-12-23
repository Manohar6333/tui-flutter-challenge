import 'dart:io';

final class ApiConfig {
  const ApiConfig._();

  static Uri get baseUrl {
    const configured = String.fromEnvironment('API_BASE_URL');
    final value = configured.isNotEmpty
        ? configured
        : Platform.isAndroid
        ? 'http://10.0.2.2:8000'
        : 'http://localhost:8000';
    final uri = Uri.parse(value);
    if (!['http', 'https'].contains(uri.scheme) ||
        uri.host.isEmpty ||
        uri.hasQuery ||
        uri.hasFragment) {
      throw ArgumentError('API_BASE_URL must be an HTTP(S) base URL');
    }
    return uri;
  }
}
