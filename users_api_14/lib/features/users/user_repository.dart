import 'user.dart';

typedef UsersResult = ({List<User> items, bool fromCache});

/// The contract. Models depend on this, never on an implementation.
///   * HttpUserRepository — the real one (http_user_repository.dart)
///   * FakeUserRepository — two users built in Dart (tests, demo mode)
abstract interface class UserRepository {
  Future<UsersResult> getAll();

  Future<User> getById(int id);

  Future<User> create(User draft);
}
