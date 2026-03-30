import 'dart:convert';

import 'package:http/http.dart' as http;

import '../config/env.dart';

class ApiClient {
  ApiClient({required this.baseUrl, http.Client? client})
    : _client = client ?? http.Client();

  final String baseUrl;
  final http.Client _client;

  Future<dynamic> get(String path) async {
    final response = await _client
        .get(_uri(path), headers: _headers)
        .timeout(Env.apiTimeout);
    return _decode(response);
  }

  Future<dynamic> post(String path, {Map<String, dynamic>? body}) async {
    final response = await _client
        .post(
          _uri(path),
          headers: _headers,
          body: jsonEncode(body ?? <String, dynamic>{}),
        )
        .timeout(Env.apiTimeout);
    return _decode(response);
  }

  Future<dynamic> delete(String path) async {
    final response = await _client
        .delete(_uri(path), headers: _headers)
        .timeout(Env.apiTimeout);
    return _decode(response);
  }

  Uri _uri(String path) => Uri.parse('$baseUrl$path');

  Map<String, String> get _headers => const {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
  };

  dynamic _decode(http.Response response) {
    dynamic parsedBody;

    if (response.body.isNotEmpty) {
      try {
        parsedBody = jsonDecode(response.body);
      } on FormatException {
        parsedBody = response.body;
      }
    }

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return parsedBody;
    }

    throw ApiException(
      message: parsedBody is Map<String, dynamic>
          ? parsedBody['message']?.toString() ?? 'Request failed.'
          : 'Request failed with status ${response.statusCode}.',
      statusCode: response.statusCode,
    );
  }
}

class ApiException implements Exception {
  ApiException({required this.message, required this.statusCode});

  final String message;
  final int statusCode;

  @override
  String toString() => 'ApiException($statusCode): $message';
}
