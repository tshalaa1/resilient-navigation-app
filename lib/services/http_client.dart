import 'dart:async';

import 'package:http/http.dart' as http;

class ResilientHttp {
  final Duration timeout;
  final int retries;
  final Map<String, String> defaultHeaders;

  ResilientHttp({
    this.timeout = const Duration(seconds: 6),
    this.retries = 2,
    this.defaultHeaders = const {},
  });

  Future<http.Response> get(Uri uri, {Map<String, String>? headers}) async {
    int attempt = 0;
    late Object lastError;
    while (attempt <= retries) {
      try {
        final resp = await http
            .get(uri, headers: {...defaultHeaders, ...(headers ?? {})})
            .timeout(timeout);
        if (resp.statusCode >= 200 && resp.statusCode < 400) return resp;
        lastError = 'HTTP ${resp.statusCode}';
      } on Object catch (e) {
        lastError = e;
      }
      attempt++;
      await Future.delayed(Duration(milliseconds: 250 * attempt));
    }
    throw lastError;
  }
}
