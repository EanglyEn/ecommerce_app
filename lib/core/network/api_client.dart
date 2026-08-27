import 'dart:convert';

import 'package:http/http.dart' as http;

import 'api_config.dart';
import 'api_exception.dart';

class ApiClient {
  final http.Client _client;
  final String baseUrl;
  final String? Function()? tokenReader;

  ApiClient({
    http.Client? client,
    this.baseUrl = ApiConfig.baseUrl,
    this.tokenReader,
  }) : _client = client ?? http.Client();

  Future<dynamic> get(String path) async {
    return _send(() => _client.get(_uri(path), headers: _headers()));
  }

  Future<dynamic> post(String path, {Map<String, dynamic>? body}) async {
    return _send(
      () => _client.post(
        _uri(path),
        headers: _headers(),
        body: jsonEncode(body ?? const <String, dynamic>{}),
      ),
    );
  }

  Uri _uri(String path) => Uri.parse('$baseUrl$path');

  Map<String, String> _headers() {
    final token = tokenReader?.call();
    return {
      'Accept': 'application/json',
      'Content-Type': 'application/json',
      if (token != null && token.isNotEmpty) 'Authorization': 'Bearer $token',
    };
  }

  Future<dynamic> _send(Future<http.Response> Function() request) async {
    try {
      final response = await request();
      final payload = response.body.isEmpty ? null : jsonDecode(response.body);
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw ApiException(
          _message(payload) ?? 'Request failed',
          statusCode: response.statusCode,
        );
      }
      return payload;
    } on ApiException {
      rethrow;
    } on FormatException {
      throw const ApiException('The server returned invalid JSON.');
    } catch (_) {
      throw const ApiException('Unable to connect to the server.');
    }
  }

  String? _message(dynamic payload) {
    if (payload is Map<String, dynamic> && payload['message'] is String) {
      return payload['message'] as String;
    }
    return null;
  }

  void dispose() => _client.close();
}
