import 'dart:async';
import 'dart:convert';
import 'dart:developer';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:http/io_client.dart';

import '../storage/secure_store.dart';
import 'api_exception.dart';

class ApiClient {
  /// [client] is optional: main.dart passes nothing and gets a real
  /// IOClient; tests pass a MockClient from package:http/testing.
  ApiClient(
    this._store, {
    http.Client? client,
    this.host = 'jsonplaceholder.typicode.com',
  }) : _client = client ?? _defaultClient();

  static http.Client _defaultClient() => IOClient(
    HttpClient()..connectionTimeout = const Duration(seconds: 10),
  );

  final http.Client _client;
  final SecureStore _store;
  final String host;

  Future<Map<String, String>> _headers() async => {
    'Accept': 'application/json',
    if (await _store.readToken() case final t?) 'Authorization': 'Bearer $t',
  };

  Future<http.Response> get(String path, {Map<String, String>? query}) async {
    final headers = await _headers();
    final r = await _send(
      () => _client.get(Uri.https(host, path, query), headers: headers),
    );
    _check(r);
    return r;
  }

  Future<http.Response> post(String path, Map<String, dynamic> body) async {
    final headers = {...await _headers(), 'Content-Type': 'application/json'};
    final r = await _send(
      () => _client.post(
        Uri.https(host, path),
        headers: headers,
        body: jsonEncode(body),
      ),
    );
    _check(r);
    return r;
  }

  dynamic decode(http.Response r) {
    try {
      return jsonDecode(r.body);
    } on FormatException catch (e) {
      throw BadResponseException('not JSON: ${e.message}');
    }
  }

  Future<http.Response> _send(Future<http.Response> Function() call) async {
    try {
      final r = await call().timeout(const Duration(seconds: 10));
      if (kDebugMode) {
        log(
          '${r.request?.method} ${r.request?.url} -> ${r.statusCode} '
          '(${r.bodyBytes.length} B)',
          name: 'api',
        );
      }
      return r;
    } on SocketException {
      throw const NoConnectionException();
    } on TimeoutException {
      throw const NoConnectionException();
    }
  }

  void _check(http.Response r) {
    final s = r.statusCode;
    if (s == 401) throw const UnauthorizedException();
    if (s == 404) throw const NotFoundException();
    if (s >= 500) throw ServerException(s);
  }
}
