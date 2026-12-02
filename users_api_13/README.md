# users_api_13 — Practice 13: Where Things Go

The users app from Practices 11–12 (`users_api`, `users_api_12`), now
feature-first. Every repository sits behind an interface with a real and a
fake implementation, and every rule has a test.

**One rule:** dependencies point down. Screens watch models, models use
repositories, repositories touch the world, and nothing points back up.

```
lib/
  main.dart                     composition root (the only HttpUserRepository call)
  app.dart
  core/api/                     ApiClient, sealed ApiException
  core/storage/                 SecureStore
  features/users/               User, UserRepository (interface),
                                HttpUserRepository, FakeUserRepository,
                                UsersCache, UsersModel, screens, widgets/
  features/auth/                AuthModel, AuthException, LoginScreen
  features/settings/            SettingsModel, SettingsScreen
  features/profile/             ProfileScreen
test/                           mirrors lib/
  fakes/                        FakeUserRepository (re-export), FakeSecureStore
  fixtures/user1_json.dart      real JSON of user 1
  features/users/*_test.dart
tool/check_layers.sh            the layer rule as a script
```

## Run

```bash
flutter pub get
flutter run                 # real API
flutter test                # offline, no emulator
bash tool/check_layers.sh   # prints nothing when the layers hold
```

**Demo mode** (no network, two users, instant): in `lib/main.dart`, uncomment
the `FakeUserRepository` import and line, and comment out the
`HttpUserRepository` line.

## Quality checklist

<!-- Run the four commands and paste the REAL output in place of each <...>. -->

```
$ flutter analyze
<paste: No issues found!>

$ dart format .
<paste: Formatted N files (0 changed) in X seconds.>

$ flutter test
<paste: 00:0X +12: All tests passed!>

$ bash tool/check_layers.sh
<nothing>
```
