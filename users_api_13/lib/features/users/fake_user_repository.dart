import '../../core/api/api_exception.dart';
import 'user.dart';
import 'user_repository.dart';

/// Two users built in Dart: no network, no disk, no clock (unless [delay]).
///
/// It lives in lib/ so main.dart can switch to it (demo mode);
/// test/fakes/fake_user_repository.dart re-exports it for the tests.
class FakeUserRepository implements UserRepository {
  FakeUserRepository({this.fail = false, this.delay = Duration.zero});

  /// When true every call throws [NoConnectionException].
  final bool fail;

  /// Lets a widget test see the loading state between a tap and the result.
  final Duration delay;

  // Same shape as the real API. Level 5 plants the bug here:
  // change '-37.3159' to -37.3159 (a number) and run the app.
  static final List<Map<String, dynamic>> _seed = [
    {
      'id': 1,
      'name': 'Leanne Graham',
      'username': 'Bret',
      'email': 'Sincere@april.biz',
      'address': {
        'street': 'Kulas Light',
        'suite': 'Apt. 556',
        'city': 'Gwenborough',
        'zipcode': '92998-3874',
        'geo': {'lat': '-37.3159', 'lng': '81.1496'},
      },
      'phone': '1-770-736-8031 x56442',
      'website': 'hildegard.org',
      'company': {
        'name': 'Romaguera-Crona',
        'catchPhrase': 'Multi-layered client-server neural-net',
      },
    },
    {
      'id': 2,
      'name': 'Ervin Howell',
      'username': 'Antonette',
      'email': 'Shanna@melissa.tv',
      'address': {
        'street': 'Victor Plains',
        'suite': 'Suite 879',
        'city': 'Wisokyburgh',
        'zipcode': '90566-7771',
        'geo': {'lat': '-43.9509', 'lng': '-34.4618'},
      },
      'phone': '010-692-6593 x09125',
      'website': 'anastasia.net',
      'company': {
        'name': 'Deckow-Crist',
        'catchPhrase': 'Proactive didactic contingency',
      },
    },
  ];

  Future<void> _wait() async {
    // No timer at all when delay is zero: unit tests stay instant.
    if (delay > Duration.zero) await Future<void>.delayed(delay);
    if (fail) throw const NoConnectionException();
  }

  @override
  Future<UsersResult> getAll() async {
    await _wait();
    final users = [for (final json in _seed) User.fromJson(json)];
    return (items: users, fromCache: false);
  }

  @override
  Future<User> getById(int id) async {
    final all = await getAll();
    for (final user in all.items) {
      if (user.id == id) return user;
    }
    throw const NotFoundException();
  }

  @override
  Future<User> create(User draft) async {
    await _wait();
    return User(
      id: _seed.length + 1,
      name: draft.name,
      username: draft.username,
      email: draft.email,
      phone: draft.phone,
      website: draft.website,
      address: draft.address,
      company: draft.company,
    );
  }
}
