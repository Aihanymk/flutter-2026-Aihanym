import 'dart:developer';

import 'package:http/http.dart' as http;

import '../../core/api/api_client.dart';
import '../../core/api/api_exception.dart';
import 'user.dart';
import 'user_repository.dart';
import 'users_cache.dart';

/// The real repository: ApiClient for the wire, UsersCache for offline.
/// This is the trust boundary: a broken server contract becomes a
/// BadResponseException here (see _parse), never a crash in the UI.
class HttpUserRepository implements UserRepository {
  HttpUserRepository(this._api, this._cache);

  final ApiClient _api;
  final UsersCache _cache;

  @override
  Future<UsersResult> getAll() async {
    try {
      final fresh = await _fetch();
      await _cache.save(fresh);
      return (items: fresh, fromCache: false);
    } on NoConnectionException {
      final saved = await _cache.load();
      if (saved == null) rethrow;
      return (items: saved, fromCache: true);
    }
  }

  Future<List<User>> _fetch() async {
    final r = await _api.get('/users');
    final body = _api.decode(r);
    return _parse('users', () {
      return (body as List<dynamic>)
          .map((e) => User.fromJson(e as Map<String, dynamic>))
          .toList();
    });
  }

  @override
  Future<User> getById(int id) async {
    final r = await _api.get('/users/$id');
    final body = _api.decode(r);
    return _parse(
      'users/$id',
      () => User.fromJson(body as Map<String, dynamic>),
    );
  }

  @override
  Future<User> create(User draft) async {
    final payload = draft.toJson()..remove('id');
    final http.Response r = await _api.post('/users', payload);
    if (r.statusCode != 201) {
      throw BadResponseException(
        'POST users: expected 201, got ${r.statusCode}',
      );
    }
    final body = _api.decode(r);
    return _parse(
      'POST users',
      () => User.fromJson(body as Map<String, dynamic>),
    );
  }

  T _parse<T>(String what, T Function() build) {
    try {
      return build();
    } on TypeError catch (e, st) {
      // #0 of the trace is inside fromJson; the decision is made here.
      log('$what: contract broken', name: 'users', error: e, stackTrace: st);
      throw BadResponseException('$what: $e');
    } on FormatException catch (e) {
      throw BadResponseException('$what: $e');
    }
  }
}
