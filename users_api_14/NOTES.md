# NOTES — Practice 14: Ship It

## Level 1 — identity and version

- applicationId and namespace: `kz.aihanym.users` (`android/app/build.gradle.kts`),
  `MainActivity.kt` moved to `kotlin/kz/aihanym/users/`.
- Package name `users_app`, description says what the app is.
- Version `1.0.1+2` in `pubspec.yaml`; Gradle reads it through
  `flutter.versionCode` / `flutter.versionName`.

`version: 1.0.1+2` has two halves:

- **`1.0.1`** is the *version name* (`versionName` on Android,
  `CFBundleShortVersionString` on iOS). It is for **people**: the store page,
  the About screen and the release notes show it. It follows major.minor.patch.
- **`2`** is the *build number* (`versionCode` / `CFBundleVersion`). It is for
  **the store**: an integer that must be **greater on every upload**, or Play
  refuses the file. People never see it.

So the half that must change on every upload is the build number.

If `versionCode = 1` were hard-coded in Gradle, pubspec could say `+3` but the
APK would still carry `1` and About would show `(1)`. That is the "third upload
rejected" problem: the store sees the same versionCode again.

**Why About shows `2002`:** the release was built with `--split-per-abi`, and
Flutter adds `1000 × ABI` to the versionCode (arm64-v8a is ABI 2) so the store
can tell the split APKs apart. `2` from pubspec becomes `2002` in the arm64 APK.

## Level 2 — the key

The keystore was created outside the project folder:

```bash
keytool -genkey -v -keystore ~/upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload -dname "CN=Aihanym Kinayatova, OU=kbtu, O=KBTU, L=Almaty, ST=Almaty, C=KZ"
```

- **Backup:** a copy of `upload-keystore.jks` is in iCloud Drive. The password
  is not written here.
- `android/key.properties` points to it. It is in `.gitignore`, and only
  `android/key.properties.example` (no passwords) is committed.
- `git log --all --diff-filter=A --name-only --pretty=format: | grep -e jks -e key.properties`
  prints only `users_api_14/android/key.properties.example`, so no key and no
  password was ever committed.
- `build.gradle.kts` signs `release` with `signingConfigs.getByName("release")`,
  not `"debug"`.

**Checking the signature.** `keytool -printcert -jarfile build/app/outputs/flutter-apk/app-release.apk`
prints "Not a signed jar file". This APK is signed only with APK Signature
Scheme v2/v3 (minSdk ≥ 24, so there is no v1 JAR signature that keytool can
read). `apksigner verify --print-certs` shows the real signer:

```
Signer #1 certificate DN: CN=Aihanym Kinayatova, OU=kbtu, O=KBTU, L=Almaty, ST=Almaty, C=KZ
Signer #1 certificate SHA-256 digest: f248d5d8d7a680e57e2c5f32f35cd86740fb4ac2e093ccf6a4c16812c6eb5137
```

It matches the fingerprint of `upload` in `~/upload-keystore.jks`
(`F2:48:D5:D8:…`), so the release is signed with my key, not "Android Debug".

**If I had committed the key and the applicationId:** a classmate could build
their own APK with `kz.aihanym.users` and sign it with my key. Android would
accept it as an *update* of my app, install it over mine and give it my app's
data. On the store, whoever holds the key can publish versions in my name.

**What Play App Signing changes:** Google keeps the real *app signing key*,
and my key becomes only an *upload key*. If the upload key leaks or is lost,
Google support can reset it, and users' phones never see the change. Without
Play App Signing, a lost key means the app can never be updated again.

**Scrubbing a file from git history** (and then changing the key, because it
is already public):

```bash
git filter-repo --invert-paths --path android/key.properties --path upload-keystore.jks
git push --force --all
```

## Level 3 — environments

`lib/core/env.dart` is the only file that calls `fromEnvironment`
(`tool/check_layers.sh` checks this). `main.dart` chooses
`FakeUserRepository` or `HttpUserRepository` through `Env.useFakes` and gives
`ApiClient` the host from `Env`. Config files: `env/local.json`,
`env/prod.json`.

- `flutter run`: About shows `debug · local · jsonplaceholder.typicode.com`.
- `--dart-define=USE_FAKES=true`: two users built in Dart, the app never
  touches the network, so it works even in airplane mode.
- `--dart-define=ENV=staging --dart-define=API_HOST=example.invalid`: About
  shows `staging · example.invalid`, and the list shows the Offline view
  because that host does not exist.
- The release was built with `--dart-define-from-file=env/prod.json`: About
  shows `release · prod`.
- A release built **without** the env file falls back to the defaults, and
  About would show `local`. That one line tells you the wrong build was shipped.

**Why the developer host switch cannot use `fromEnvironment`:** `--dart-define`
values are compile-time constants, baked into the binary when it is built.
Changing them needs a new build. A tester who wants to switch hosts while the
app runs needs a value that is read at runtime and saved, so the switch stores
the host in `shared_preferences` (key `devApiHost`) and `ApiClient` picks it up
immediately.

**Why it must never be visible in a release build:** anyone holding the APK
could point the app at a server they control and read or fake the data, and it
would reveal internal hosts. The tile is wrapped in `if (kDebugMode)`, and
`Env.effectiveHost` ignores the saved host when `kDebugMode` is false. Because
`kDebugMode` is a constant, this code is removed from the release build. On
the installed release, Settings has no "Developer: API host" tile.

## Level 4 — icon, splash, name

- Icon: `assets/icon/icon.png` (1024×1024, no alpha) plus an adaptive
  foreground on `#3F51B5`, generated with `dart run flutter_launcher_icons`.
- Splash: `assets/splash/splash.png` and `assets/splash/android12.png`
  (Android 12 draws the icon inside a circle), generated with
  `dart run flutter_native_splash:create`.
- Name: `android:label="Users"`, `CFBundleDisplayName` "Users".
- The generated platform files are committed (`screenshot_home_icon.png`).

**INTERNET permission:** it is in the main `AndroidManifest.xml`. Debug builds
work without it because the debug manifest adds INTERNET automatically. A
release without it would show the Offline view instantly and forever, because
every request fails before it leaves the phone.

## Level 5 — the release

```bash
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symbols --dart-define-from-file=env/prod.json
```

| Build | Size |
|---|---|
| `flutter build apk --debug` | 156 MB |
| `app-arm64-v8a-release.apk` (split, obfuscated) | 18.2 MB |

The release is about 8× smaller: no debug engine (JIT, service extensions),
only one CPU architecture per APK, tree-shaken icons (MaterialIcons 1.6 MB →
4.5 KB), and obfuscated code with the debug info moved out to `symbols/`.

The arm64 APK and its symbols (`app.android-arm.symbols`,
`app.android-arm64.symbols`, `app.android-x64.symbols`) are archived together
in `releases/1.0.1+2/`. The folder is gitignored, because symbols belong to
this exact build only.

**A crash log without symbols** shows no file names or lines, only addresses
and obfuscated names like `#00 abs 000000000045a2c4 virt … _kDartIsolateSnapshotInstructions+0x3e2c4`.
To turn it back into file names and line numbers:

```bash
flutter symbolize -i crash.txt -d releases/1.0.1+2/symbols/app.android-arm64.symbols
```

`flutter build appbundle` produced `app-release.aab` (52.7 MB, all ABIs
inside). It is what the store accepts, but it cannot be installed on a phone
directly: the store cuts one APK per device out of it.

**GitHub Release:** [v1.0.1](https://github.com/Aihanymk/flutter-2026-Aihanym/releases/tag/v1.0.1)
with `app-arm64-v8a-release.apk` attached (`screenshot_release_page.png`).

**Install test.** I have only an iPhone and no Android phone was available,
so I did the closest thing: on the Pixel 7 (API 35) emulator I uninstalled the
debug build and installed `app-arm64-v8a-release.apk` from the file
(`adb install`), not from the IDE. What I checked:

- cold start with my icon and splash;
- the list of 10 users from the real API;
- airplane mode: the saved list shows with "Saved data · no connection";
- Take photo with the permission denied: it shows "Camera permission is
  needed…" and the app does not crash;
- rotation keeps the list and filters;
- About shows `1.0.1 (2002) · release · prod · jsonplaceholder.typicode.com`,
  and Settings has no developer host switch (`screenshot_about_release.png`).

A real Android phone over mobile data is still to do.