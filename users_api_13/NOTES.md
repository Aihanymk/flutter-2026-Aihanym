# NOTES — Practice 13: Where Things Go

## Level 1 — the layer rule

The first run of `tool/check_layers.sh` printed `lib/main.dart`: it imported
`package:http/io_client.dart` to build the `IOClient`. I moved that into
`ApiClient` (`core/api`), and now the script prints nothing.

Experiment: I added `import 'package:http/http.dart' as http;` to
`users_screen.dart`. The app compiled and ran, but the script printed
`lib/features/users/users_screen.dart`. The compiler has no opinion about
layers; the script does. I removed the import.

## Level 2 — why the old model could not be tested

`grep -rn "HttpUserRepository(" lib/` shows the call in `main.dart` and the
constructor declaration inside `http_user_repository.dart`. The object is
created in one place only: `main.dart`, the composition root.

The first line I could not write against the old model was the arrange step:
a model that builds its own repository gives no way to hand it one that fails,
so "NoConnection sets error" would need the Wi-Fi switched off for real.

## Level 4 — why widgets, not `_buildX()` methods

A widget can be `const` (Flutter skips rebuilding it), has its own rebuild
scope, appears by name in DevTools, and can be pumped and tested on its own.
A method is just code pasted into the parent's `build()` and gets none of
that.

## Level 5 — reading the trace

Planted bug: in `FakeUserRepository`, user 1 got
`'geo': {'lat': -37.3159, 'lng': '81.1496'}` (a number, not a string), and
`main.dart` was switched to `FakeUserRepository()`.

```
E/flutter: Unhandled Exception: type 'double' is not a subtype of type 'String' in type cast
#0      new Geo.fromJson (package:users_api_13/features/users/user.dart:5:35)
#1      new Address.fromJson (package:users_api_13/features/users/user.dart:32:10)
#2      new User.fromJson (package:users_api_13/features/users/user.dart:91:16)
#3      FakeUserRepository.getAll (package:users_api_13/features/users/fake_user_repository.dart:70:46)
<asynchronous suspension>
#4      UsersModel.load (package:users_api_13/features/users/users_model.dart:35:22)
<asynchronous suspension>
```

1. **The message:** `type 'double' is not a subtype of type 'String' in type cast`.
   A `double` value hit an `as String`.
2. **My first frame:** `#0 Geo.fromJson … user.dart:5:35`. Line 5 is
   `lat: double.parse(json['lat'] as String)`; column 35 is the `as`. It is the
   first frame in `package:users_api_13`, so it is my code.
3. **The path:** `Geo.fromJson ← Address.fromJson ← User.fromJson ←
   FakeUserRepository.getAll ← <asynchronous suspension> ← UsersModel.load`.
   `<asynchronous suspension>` marks the `await _repo.getAll()` in `load()`,
   where the call crossed an async gap.

**The data that went in:** field `address.geo.lat` of user 1 (Leanne Graham)
was the number `-37.3159` instead of the string `"-37.3159"`.

**Why #0 is the right place to throw and the wrong place to fix:**
`Geo.fromJson` is where the false claim (`as String`) is detected, so it
should throw there. But it does not know where the data came from, so it
cannot decide what to do about it. The repository is the trust boundary: it
knows the data came from the server, so it maps the `TypeError` to
`BadResponseException`, and the screen shows an error instead of crashing.

**Tests:**
- `test/features/users/user_test.dart`, *lat as a number instead of a string
  throws TypeError*, reproduces the crash.
- `test/features/users/http_user_repository_test.dart`, *lat as a number →
  BadResponseException, not a crash*, checks the fixed behaviour.