# NOTES — Practice 14: Ship It

## Level 1 — identity and version

`version: 1.0.1+2` has two halves:

- **`1.0.1`** is the *version name* (`versionName` on Android,
  `CFBundleShortVersionString` on iOS). It is for **people**: the store page,
  the About screen and the release notes show it. It follows major.minor.patch.
- **`2`** is the *build number* (`versionCode` / `CFBundleVersion`). It is for
  **the store**: an integer that must be **greater on every upload**, or Play
  refuses the file. People never see it.

So the half that must change on every upload is the build number (`+2`). The
Gradle file reads both from pubspec (`flutter.versionCode`,
`flutter.versionName`), so I edit one file only.

Experiment: I hard-coded `versionCode = 1` in Gradle and bumped pubspec to
`+3`. About still showed `(1)`, which is the "third upload rejected" problem
from the lecture. I put `flutter.versionCode` back.

Note: an APK built with `--split-per-abi` shows a build number like `2002`
in About. Flutter adds `1000 × ABI` to the versionCode (arm64 is ABI 2) so
the store can tell the split APKs apart.

## Level 2 — the key

- The keystore was created with
  `keytool -genkey -v -keystore ~/upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload`,
  outside the project folder.
- **Backup:** `iCloud Drive` (the password is not written here).
- `git status` shows neither `android/key.properties` nor the `.jks`: both are ignored.

`keytool -printcert -jarfile build/app/outputs/flutter-apk/app-release.apk`:

```
`keytool -printcert -jarfile build/app/outputs/flutter-apk/app-release.apk`
prints "Not a signed jar file": this APK is signed only with APK Signature
Scheme v2/v3 (minSdk ≥ 24, so there is no v1 JAR signature that keytool can
read). `apksigner verify --print-certs` shows the real signer:

```
Signer #1 certificate DN: CN=Aihanym Kinayatova, OU=kbtu, O=KBTU, L=Almaty, ST=Almaty, C=KZ
Signer #1 certificate SHA-256 digest: f248d5d8d7a680e57e2c5f32f35cd86740fb4ac2e093ccf6a4c16812c6eb5137
```

It matches the fingerprint of `upload` in `~/upload-keystore.jks`, so the
release is signed with my key, not "Android Debug".
```

**If I had committed the key and the applicationId:** a classmate could build
their own APK with `kz.aihanym.users` and sign it with my key. Android would
accept it as an *update* of my app: it would install over mine and get my
app's data. On the store, whoever holds the key can publish versions in my
name.

**What Play App Signing changes:** Google keeps the real *app signing key*,
and my key becomes only an *upload key*. If the upload key leaks or is lost,
Google support can reset it, and users' phones never see the change. Without
Play App Signing, a lost key means the app can never be updated again.

**Scrubbing a file from git history** (then change the key, because it is
already public):

```bash
git filter-repo --invert-paths --path android/key.properties --path upload-keystore.jks
git push --force --all
```

## Level 3 — environments

`lib/core/env.dart` is the only file that calls `fromEnvironment`
(`grep -rn fromEnvironment lib/` prints only it, and `tool/check_layers.sh`
checks this). `main.dart` chooses `FakeUserRepository` or
`HttpUserRepository` through `Env.useFakes` and passes `Env.host` to
`ApiClient`.

**Why the developer host switch cannot use `fromEnvironment`:** `--dart-define`
values are compile-time constants, baked into the binary when it is built.
Changing them means a new build. A tester who wants to switch hosts while the
app runs needs a value that is read at runtime and saved, so the switch stores
the host in `shared_preferences`.

**Why it must never be visible in a release build:** anyone holding the APK
could point the app at a server they control and read or fake the data, and it
would reveal internal hosts. The tile is wrapped in `if (kDebugMode)`, and
`Env.effectiveHost` ignores the saved host when `kDebugMode` is false. Because
`kDebugMode` is a constant, the code is removed from the release build.

Experiments:

- `USE_FAKES=true` with airplane mode on: two users, About shows the host,
  and the app never tried the network.
- `--dart-define=ENV=staging --dart-define=API_HOST=example.invalid`: About
  shows `staging · example.invalid`, and the list shows the Offline view
  because that host does not exist.
- A release built **without** the env file falls back to the defaults
  (`ENV=local`, the public host). About shows `local`, which tells you in one
  line that the wrong build was shipped.

## Level 4 — icon, splash, name

`dart run flutter_launcher_icons` and `dart run flutter_native_splash:create`
generated the platform files. The app is called "Users" on the home screen.

Experiment: without `<uses-permission android:name="android.permission.INTERNET"/>`
in the main manifest, the release APK showed the Offline view instantly and
forever. Debug builds hide this because the debug manifest adds INTERNET for
you. I put the line back.

## Level 5 — the release

| Build | Size |
|---|---|
| `flutter build apk --debug` | 156 MB |
| `app-arm64-v8a-release.apk` (split, obfuscated) | 18.2 MB |

Release is ~8× smaller: no debug engine (JIT, observatory), only one CPU
architecture per APK, tree-shaken icons (MaterialIcons 1.6 MB → 4.5 KB),
obfuscated code with the debug info moved out to `symbols/`.

The arm64 APK and `symbols/` are archived together in
`releases/1.0.1+2/` (gitignored: symbols belong to this exact build).

**A crash log without symbols** shows no file names or lines, only addresses
and obfuscated names like `#00 abs 000000000045a2c4 virt ... _kDartIsolateSnapshotInstructions+0x3e2c4`.
To turn it back into file names and line numbers:

```bash
flutter symbolize -i crash.txt -d releases/1.0.1+2/symbols/app.android-arm64.symbols
```

`flutter build appbundle` produced an `.aab`. It is what the store accepts,
but it cannot be installed on a phone directly.

**On a real phone** (installed from the file, over mobile data): first launch
OK, airplane mode shows the saved list with the Offline banner, Take photo
with the permission denied shows the explanation, rotation keeps the state,
and About shows `1.0.1 (…) · release · prod · jsonplaceholder.typicode.com`
(`screenshot_about_release.png`).
