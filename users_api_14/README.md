# Users — Practice 14: Ship It

The users app from Practices 11–13, ready to leave the laptop. It has its own
identity (`kz.aihanym.users`), a version the store accepts (`1.0.1+2`), a
release signed with my own upload key, one codebase with several environments,
its own icon, splash and name, and an About screen that says which build you
are holding.

**Try it on your phone:** download `app-arm64-v8a-release.apk` from the
[GitHub Release v1.0.1](https://github.com/Aihanymk/flutter-2026-Aihanym/releases/tag/v1.0.1).

## Run and build

```bash
flutter run
flutter run --dart-define=USE_FAKES=true
flutter run --dart-define-from-file=env/local.json
flutter build apk --release --dart-define-from-file=env/prod.json
```

| Command | What you get |
|---|---|
| `flutter run` | defaults: `ENV=local`, public host, real network |
| `--dart-define=USE_FAKES=true` | two users built in Dart, no network at all |
| `--dart-define-from-file=env/local.json` | local environment from a file |
| `build apk --release … env/prod.json` | the production release (`ENV=prod`) |

The release that is shipped:

```bash
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symbols --dart-define-from-file=env/prod.json
```

Signing needs `android/key.properties`, which is never committed. Copy
`android/key.properties.example` and put in your own passwords and the path to
your keystore.

## Pre-release checklist

- [x] **Identity:** applicationId `kz.aihanym.users`, reverse-domain, not `com.example` (`build.gradle.kts`)
- [x] **Version:** `1.0.1+2` in pubspec; `versionCode`/`versionName` come from `flutter.*` (About shows `1.0.1`)
- [x] **Signed with my key:** `apksigner verify --print-certs` shows `CN=Aihanym Kinayatova`, not "Android Debug" (NOTES.md)
- [x] **Key backed up:** the keystore has a copy in iCloud Drive, outside the project
- [x] **No secrets in git:** `.jks` and `key.properties` are ignored; `git log --all --diff-filter=A --name-only --pretty=format: | grep -e jks -e key.properties` prints only `key.properties.example`
- [x] **Production config:** built with `env/prod.json`; About shows `release · prod`
- [x] **No debug tools in release:** the developer host switch is behind `kDebugMode` and is absent in the release build
- [x] **INTERNET permission** in the main `AndroidManifest.xml`
- [x] **App name:** "Users" (`android:label`, `CFBundleDisplayName`)
- [x] **Icon and splash:** adaptive icon, splash, Android 12 splash (`screenshot_home_icon.png`)
- [x] **Obfuscated, symbols kept:** `--obfuscate --split-debug-info`; symbols archived in `releases/1.0.1+2/symbols`
- [x] **Install from the file:** release APK installed on the emulator with `adb install`, not from the IDE; offline, denied camera and rotation checked; no Android phone available (`screenshot_about_release.png`)
- [x] **GitHub Release:** v1.0.1 with the arm64 APK attached (`screenshot_release_page.png`)
- [x] **Quality gate:** `flutter analyze` 0 issues, `dart format .` clean, `flutter test` green, `tool/check_layers.sh` empty

## Quality checklist

```
$ flutter analyze
Analyzing users_api_14...
No issues found! (ran in 3.7s)

$ dart format .
Formatted 46 files (0 changed) in 0.94 seconds.

$ flutter test
00:05 +15: All tests passed!

$ bash tool/check_layers.sh
```