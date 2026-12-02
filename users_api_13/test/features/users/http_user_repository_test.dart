import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:users_api_13/core/api/api_client.dart';
import 'package:users_api_13/core/api/api_exception.dart';
import 'package:users_api_13/features/users/http_user_repository.dart';
import 'package:users_api_13/features/users/users_cache.dart';

import '../../fakes/fake_secure_store.dart';

/// A real HttpUserRepository whose "network" is a function.
/// This is why ApiClient accepts an http.Client in its constructor.
HttpUserRepository repoWith(MockClientHandler handler) => HttpUserRepository(
  ApiClient(FakeSecureStore(), client: MockClient(handler)),
  UsersCache(), // getById never touches the cache
);

void main() {
  group('HttpUserRepository: status → exception', () {
    test('404 → NotFoundException', () async {
      final repo = repoWith(
        (_) async => http.Response('{"error":"gone"}', 404),
      );

      await expectLater(repo.getById(99), throwsA(isA<NotFoundException>()));
    });

    test('500 → ServerException', () async {
      final repo = repoWith((_) async => http.Response('oops', 500));

      await expectLater(repo.getById(1), throwsA(isA<ServerException>()));
    });

    test('SocketException → NoConnectionException', () async {
      final repo = repoWith((_) async => throw const SocketException('down'));

      await expectLater(
        repo.getById(1),
        throwsA(isA<NoConnectionException>()),
      );
    });
  });
}
