# users_api_13 — Practice 13: Where Things Go

The users app from Practices 11–12 (`users_api`, `users_api_12`), now
feature-first. Every repository sits behind an interface with a real and a
fake implementation, and every rule has a test.

**One rule:** dependencies point down. Screens watch models, models use
repositories, repositories touch the world, and nothing points back up.

## Structure

```
lib/
  main.dart                     composition root (the only HttpUserRepository call)
  app.dart
  core/api/                     ApiClient, sealed ApiException
  core/storage/                 SecureStore
  features/users/               User, UserRepository (interface),
                                HttpUserRepository, FakeUserRepository,
                                UsersCache, UsersModel, screens
  features/users/widgets/       UsersHeader, CityFilterRow, UsersEmptyView,
                                UsersErrorView, UserList, UserTile, error views
  features/auth/                AuthModel, AuthException, LoginScreen
  features/settings/            SettingsModel, SettingsScreen
  features/profile/             ProfileScreen
test/                           mirrors lib/
  fakes/                        FakeUserRepository, FakeSecureStore
  fixtures/user1_json.dart      real JSON of user 1
  features/users/               user, users_model, http_user_repository,
                                users_screen tests
tool/check_layers.sh            the layer rule as a script
```

## What was done

- **Level 1 — Feature-first.** Every file has a place: `core/` for the API and
  storage, `features/<name>/` for each feature, `test/` mirrors `lib/`.
  One class per file. `tool/check_layers.sh` checks the layer rule; its first
  run caught `package:http` in `main.dart`, which was moved into `ApiClient`.
- **Level 2 — Interfaces and fakes.** `UserRepository` is an
  `abstract interface class` with `HttpUserRepository` and
  `FakeUserRepository`. Models receive their dependencies through the
  constructor; `main.dart` is the only place that chooses implementations.
- **Level 3 — Tests.** `fromJson` (valid user, wrong type), `UsersModel`
  (items, NoConnection, city filter), `HttpUserRepository` with `MockClient`
  (404, 500, SocketException, broken JSON).
- **Level 4 — Extract widgets.** `UsersScreen` has no `_buildX()` methods;
  header, city filter, empty and error views are separate widgets. No
  `build()` is longer than 60 lines. A widget test checks the offline view
  and Retry.
- **Level 5 — Read a trace.** The planted `lat` bug is annotated in
  `NOTES.md`, reproduced in tests, and mapped to `BadResponseException` in the
  repository. `avoid_print` is enforced; logging uses `log()`.

## Run

```bash
flutter pub get
flutter run
flutter test
bash tool/check_layers.sh
```

**Demo mode** (no network, two users): in `lib/main.dart`, uncomment the two
`FakeUserRepository` lines and comment out the `HttpUserRepository` line.

## Quality checklist

```
$ flutter analyze
Analyzing users_api_13...
No issues found! (ran in 2.3s)

$ dart format .
Formatted 41 files (0 changed) in 0.32 seconds.

$ flutter test
00:10 +12: All tests passed!

$ bash tool/check_layers.sh
```