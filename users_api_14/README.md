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
| `build apk --release ... env/prod.json` | the production release (`ENV=prod`) |

The release that is shipped:

```bash
flutter build apk --release --split-per-abi --obfuscate --split-debug-info=build/symbols --dart-define-from-file=env/prod.json
```

Signing needs `android/key.properties` (never committed). Copy
`android/key.properties.example` and put in your own passwords and the path to
your keystore.

## Pre-release checklist

- [ ] **Identity:** applicationId `kz.aihanym.users`, reverse-domain, not `com.example` (`build.gradle.kts`)
- [ ] **Version:** `1.0.1+2` in pubspec; `versionCode`/`versionName` come from `flutter.*` (About shows `1.0.1`)
- [ ] **Signed with my key:** `keytool -printcert` shows alias `upload`, not "Android Debug" (NOTES.md)
- [ ] **Key backed up:** the keystore is stored outside this laptop (NOTES.md)
- [ ] **No secrets in git:** `.jks` and `key.properties` are ignored; `git log --all --diff-filter=A --name-only | grep -e jks -e key.properties` prints nothing
- [ ] **Production config:** built with `env/prod.json`; About shows `release · prod`
- [ ] **No debug tools in release:** the developer host switch is behind `kDebugMode`
- [ ] **INTERNET permission** in the main `AndroidManifest.xml`
- [ ] **App name:** "Users" (`android:label`, `CFBundleDisplayName`)
- [ ] **Icon and splash:** adaptive icon, splash, Android 12 splash (`screenshot_home_icon.png`)
- [ ] **Obfuscated, symbols kept:** `--obfuscate --split-debug-info`; symbols archived in `releases/1.0.1+2/symbols`
- [ ] **Real phone:** installed from the file over mobile data; first launch, airplane mode, denied camera, rotation (`screenshot_about_release.png`)
- [ ] **GitHub Release:** v1.0.1 with the arm64 APK attached (`screenshot_release_page.png`)
- [ ] **Quality gate:** `flutter analyze` 0 issues, `dart format .` clean, `flutter test` green, `tool/check_layers.sh` empty

## Quality checklist

```
$ flutter analyze
<paste output>

$ dart format .
<paste output>

$ flutter test
<paste output>

$ bash tool/check_layers.sh
```
