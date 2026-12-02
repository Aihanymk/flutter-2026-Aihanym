import 'package:users_api_14/core/storage/secure_store.dart';

/// In-memory token storage: no keychain, no platform channel.
class FakeSecureStore implements SecureStore {
  String? _token;

  @override
  Future<void> saveToken(String token) async => _token = token;

  @override
  Future<String?> readToken() async => _token;

  @override
  Future<void> clear() async => _token = null;
}
