# INTERVIEW — Practice 15

Every answer is three sentences: **definition · where it is in my code · one level deeper**, then stop.
The code is in the Lab 2 repository [travel-planner](https://github.com/Aihanymk/travel-planner); paths are from `lib/`.

> The question list follows the junior question bank as I remember it from the lecture. Check the numbers and the wording against the slides and correct any question that differs. Mark below what I got wrong or vague.
> ★ = took more than 40 seconds or started with "it depends" in the pair practice. Rehearse it again.

---

## Twenty questions

### 1. StatelessWidget vs StatefulWidget
A StatelessWidget only draws what its constructor gives it. A StatefulWidget has a separate `State` object that survives rebuilds and can call `setState`. `CountryTile` is stateless, and `TripFormScreen` is stateful because it owns three `TextEditingController`s and the `_dirty` and `_saving` flags. Deeper: the widget object is recreated on every rebuild but the State is kept. That is why the controllers live in the State and not in the widget.

### 2. What is BuildContext?
BuildContext is the widget's position in the tree, and a widget uses it to find things above it. `catalogue_screen.dart` calls `context.watch<CatalogueModel>()`, which walks up to the `MultiProvider` in `main.dart`. Deeper: a context from above a provider cannot see that provider; that is `ProviderNotFoundException`. It is why `MultiProvider` wraps the whole `App`, and why `CountryDetailModel` gets its own `ChangeNotifierProvider` inside the route in `app.dart`.

### 3. The State lifecycle: initState, build, dispose ★
`initState` runs once when the State is created, `build` runs on every rebuild, and `dispose` runs once when the State leaves the tree. `TripFormScreen` disposes its three controllers in `dispose()`, and `SearchField` cancels its debounce `Timer` there. Deeper: `initState` runs inside the first build. My `HomeScreen` called `load()` there, the model notified straight away, and Flutter threw "setState() called during build". The fix was `WidgetsBinding.instance.addPostFrameCallback` (see `docs/trace.md`).

### 4. What does setState do, and when not to use it?
`setState` marks this State dirty, so its `build` runs again on the next frame. I use it only for local screen state, like `_dirty` and `_saving` in `trip_form_screen.dart`. Deeper: data that several screens show, such as the trips list and its count on the tab badge, lives in `TripsModel`, a `ChangeNotifier`. `setState` cannot reach another screen, and calling it after `dispose` throws.

### 5. Why `const` constructors?
A `const` widget is built once at compile time and is the same object on every rebuild, so Flutter can skip it. My extracted widgets (`LoadingView`, `EmptyView`, `TripsBadgeIcon`) are `const`, and `prefer_const_constructors` is on, so `flutter analyze` finds a missing `const`. Deeper: `Env.useFakes` comes from `bool.fromEnvironment`, which is a compile-time constant. That is why even a `ListTile` whose text depends on it could be `const` in `about_screen.dart`.

### 6. When do you need a Key?
A Key tells Flutter which old element belongs to which new widget when widgets of the same type are moved, inserted or removed. My trip tiles are stateless, so deleting one from the middle moves no state. In `date_field.dart` I use `ValueKey(current)` on purpose: when the picked date changes, the key changes, and the `FormField` is rebuilt with the new initial value. Deeper: without keys, reordering *stateful* list items moves each State to the wrong item; a `ValueKey(trip.id)` fixes that.

### 7. Future, async and await
A `Future` is a value that arrives later, and `await` pauses the async function, not the UI thread, until it arrives. `TripsModel.load()` awaits `_repo.getAll()`, which awaits `ApiClient.get()`. Deeper: an error inside a future is thrown at the `await`. That is why `load()` has `try / on ApiException / finally`, so `loading` always goes back to false. My planted crash in `docs/trace.md` shows the `<asynchronous suspension>` lines where each `await` was.

### 8. FutureBuilder — and why the future is a field
`FutureBuilder` rebuilds its child when a future completes, using a snapshot that is waiting, has data or has an error. In `about_screen.dart` the future is a field: `late final Future<PackageInfo> _info = PackageInfo.fromPlatform();`. Deeper: if the future is created inside `build`, every rebuild (a theme change, for example) starts a new call and the screen flickers back to "waiting".

### 9. Future vs Stream
A Future delivers one value once; a Stream delivers many values over time. Every request in my app returns one response, so I use Futures, and `ChangeNotifier` is my "many updates" channel. Deeper: search is a stream of keystrokes in disguise. I debounce it with a `Timer` in `search_field.dart`, and `CatalogueModel` numbers each request (`_generation`) so a slow answer for "ja" can never overwrite a fast one for "jap".

### 10. Provider: watch, read, select
Provider is built on `InheritedWidget`: it puts a model into the tree, and `watch` subscribes to it and rebuilds on every change, `read` gets it once without subscribing, and `select` subscribes to one value only. `trips_screen.dart` uses `watch` in `build`, the Save button uses `read` in its callback, and `trips_badge_icon.dart` uses `context.select((TripsModel m) => m.count)`. Deeper: `watch` is `dependOnInheritedWidgetOfExactType` underneath, so it only works in `build`; `read` in `build` gives a stale UI, and with `select` the badge rebuilds only when the count changes.

### 11. ChangeNotifier and notifyListeners
A `ChangeNotifier` is a plain Dart class that holds state and calls `notifyListeners()` to make its watchers rebuild. `CatalogueModel.load()` sets `loading = true`, notifies, awaits the repository, then sets `items` or `error` and notifies again in `finally`. Deeper: the model has no `BuildContext` and no Material import, so it is tested with plain `test()` in `catalogue_model_test.dart`, and `tool/check_layers.sh` keeps it that way. It also has a `_disposed` flag, so a late answer never notifies a dead model.

### 12. Navigation and passing data ★
`Navigator.push` puts a route on the stack, `pop` removes it, and a value given to `pop` comes back to the `await` that pushed it. `trips_screen.dart` awaits `pushNamed<Trip>(Routes.tripForm, arguments: TripFormArgs.edit(trip))`, and the form pops the trip the server saved. Deeper: named routes go through one `onGenerateRoute` switch in `app.dart`, and arguments are a typed class (`TripFormArgs.edit / .newFor / .empty`), not a loose `Map`. `PopScope` stops Back when the form has unsaved changes.

### 13. HTTP requests and error handling
I send requests with the `http` package, only from `core/api/api_client.dart`, and every failure becomes one sealed `ApiException`. A `SocketException` or a timeout becomes `NoConnectionException`, 401/403 `UnauthorizedException`, 404 `NotFoundException`, 5xx `ServerException`, and broken JSON `BadResponseException`. Deeper: because the class is `sealed`, the `switch` in `error_view.dart` is checked by the compiler, so a new error type I forget to handle is a compile error, not a crash.

### 14. JSON: int vs double
`jsonDecode` turns `2500` into an `int` and `2500.5` into a `double`, so `json['budget'] as double` crashes on a whole number. In `trip.dart` I read `json.number('budget')`, which is `field<num>(key).toDouble()` in `core/api/json_fields.dart`. Deeper: on Flutter web, int and double are both JavaScript numbers, so this bug never shows in Chrome and only appears on a phone. MockAPI sends exactly `2500`.

### 15. Null safety: `?`, `!`, `late`, `required`
A type can be null only if it says so with `?`, and after a null check the compiler promotes it to the non-null type; `?.` calls only on a non-null value and `??` gives a default. In `trip_form_screen.dart`, `_original?.notes ?? ''` fills the notes field for a new and an edited trip alike; `required` marks named parameters that must be passed, and `late final _controller` in `search_field.dart` is created on first use. Deeper: promotion works only on local variables, not on fields, so a field is copied into a local first (`final error = m.error;`) or matched with `if (m.error case final error?)`, and that is how I avoid `!`.

### 16. Where to store data ★
Small settings go to `shared_preferences`, secrets to `flutter_secure_storage`, and larger data to a file in the folder `path_provider` gives. In my app: theme, default region and avatar path in `SettingsModel`; the token in `core/storage/secure_store.dart` (Keychain / Keystore); the last country list in `file_countries_cache.dart`. Deeper: the cache is in the documents folder, not the temporary one, which the system may clear. shared_preferences is plain text, so a token there could be read from a backup.

### 17. Forms and validation
A `Form` with a `GlobalKey<FormState>` runs every field's `validator` when you call `validate()`. `trip_form_screen.dart` returns early from save if `validate()` is false. The rules are plain functions in `trip_validators.dart`: `validateBudget`, `validateCountryName`, and `validateEndDate`, which checks that the end date is after the start. Deeper: plain functions are unit-tested without pumping a widget. `trip_validators_test.dart` checks the same-day case, which a widget test would easily miss.

### 18. Testing: unit, widget, integration; fakes
Unit tests check a class, widget tests render a widget in memory and tap it, and integration tests drive the real app on a device. I have 42 tests: models and validators, `ApiClient` with `MockClient` (401, 404, 500, no socket, timeout), repositories, `catalogue_model_test.dart` with a hand-controlled `ManualCountriesRepository`, and two widget tests for "offline → Retry". Deeper: a test with 🇰🇿 and ₸ in the fixture found a real bug. `response.body` falls back to Latin-1, so I now decode `utf8.decode(response.bodyBytes)`.

### 19. Hot reload, hot restart; debug, profile, release
Hot reload injects changed code and keeps the state, hot restart reruns `main()` and loses it, and native changes need a full rebuild. Debug is JIT with asserts and the DEBUG banner, profile is for measuring, and release is AOT, small and fast; my release arm64 APK is 18.6 MB. Deeper: `--dart-define` values are compiled in, so a change in `env/prod.json` needs a restart, not a reload. Code under `if (kDebugMode)`, like the request log in `api_client.dart`, is removed from release.

### 20. Permissions and plugins
A plugin is a Dart package with native Android/iOS code behind it, and a dangerous permission must be both declared and asked for at runtime. `profile_photo.dart` asks `Permission.camera.request()`; a permanent denial shows a dialog that opens Settings. `country_detail_screen.dart` checks the `bool` that `launchUrl` returns. Deeper: INTERNET must be in the *main* `AndroidManifest.xml`. The debug manifest adds it for you, so a release without it shows "No connection" forever.

---

## Checked against the slides

- Wrong or vague:
  - **10**: the slides also ask what Provider is built on (`InheritedWidget`, and `watch` = `dependOnInheritedWidgetOfExactType`); my first answer covered only the three methods. Rewritten above.
  - **15**: the slides stress type promotion and the `?.` / `??` operators; `late` and `required` are only mentioned. My first answer was mostly about `!`. Rewritten above.
- Starred ★ in the pair practice: **3**, **12**, **16**.
  - 3 and 16: over 40 seconds, because I listed every place in the project (TripFormScreen, SearchField, HomeScreen; all three storages). Fix: name one place, then go one level deeper.
  - 12: started with "it depends: forward to a new screen or back on pop". Fix: say the definition first; the two directions are the second sentence.

---

## Three stories

### A bug in five beats — emoji that broke the decoder
- **Symptom:** two tests in `http_countries_repository_test.dart` failed with `Invalid argument (string): Contains invalid characters`. The other 35 were green.
- **Wrong first guess:** a broken test fixture. I thought the emoji 🇰🇿 and the ₸ sign in the Kazakhstan JSON were "test-only" trouble and was ready to delete them.
- **What actually found it:** the stack trace pointed into `Latin1Codec.encode` inside `http.Response`. Reading how `package:http` decodes showed that `response.body` uses the charset from `Content-Type`, and when there is none it falls back to Latin-1. So the real app would have shown garbage instead of 🇰🇿 and ₸; the test only showed it first.
- **The fix:** `ApiClient.decode` now reads `jsonDecode(utf8.decode(response.bodyBytes))`, and the tests send `http.Response.bytes(utf8.encode(…))` the way a server does.
- **The habit:** I keep real non-ASCII data (emoji, ₸, Қазақстан) in test fixtures, and I read the frame where the trace leaves my code before I "fix" the test.

*(Backup story: "setState() called during build". `HomeScreen.initState` started `load()`, which notified at once during the first frame. Found by reading frames #4–#7 of the trace (`_notify` ← `load` ← `initState` ← `_firstBuild`). Fixed with `addPostFrameCallback`. Habit: nothing that notifies runs straight from `initState`.)*

### A design decision — repositories behind interfaces, and `ApiClient` takes an `http.Client`
The alternative was the model calling `http.get` itself, which is shorter and what most tutorials do. It would have cost me every error test: I could not make a model see "no connection", a 500 or a slow answer without switching off the Wi-Fi. It would also have cost `USE_FAKES`, the mode the defence machine runs with no network and no API key, which now is one choice in `main.dart`. The price was one more file per feature and passing dependencies through constructors.

### One thing I would do differently in Lab 2
I would write one widget test that pumps the whole `HomeScreen` with the fake repositories, before writing the screens. The "setState() called during build" bug was invisible to my 37 tests, because they pumped each screen alone, and I only found it by running the app for the trace. I would also start with a branch per feature instead of building on `main`. Only my last change went through a pull request, so the history shows the work but not the review.
