# Matsvep Flutter app

One Flutter codebase targets Windows and Android. The native platform folders are committed. They were created with `flutter create --org se.geeklove --project-name matsvep --platforms=android,windows .`; the Android application ID is `se.geeklove.matsvep` and both platforms display Matsvep.

Use Flutter 3.50.1 and run these commands from `app/` on Windows:

```powershell
flutter config --enable-windows-desktop
flutter pub get
flutter gen-l10n
flutter analyze
flutter test
flutter run -d windows
```

Use `flutter build apk --debug` for an unsigned Android test build. CI publishes the Windows debug build and Android debug APK as artifacts when a pull request changes `app/`, `api/openapi.yaml`, or the Flutter workflow. No signing material belongs in this repository.

The API origin is `https://backend.geeklove.se` by default. Override it at build time with `--dart-define=API_BASE_URL=https://your-host.example`; the client refuses HTTP. The committed Android manifest grants Internet access and disables cleartext traffic. Never log access tokens, refresh tokens, or request bodies containing them.

All app display text comes from `lib/l10n/app_sv.arb` and `app_en.arb`; Swedish is the fallback locale. The API client follows `../api/openapi.yaml`. From PR 2 onward, each client contract test decodes a JSON example validated against the operation's OpenAPI response schema. Server responses carry English codes and parameters; the app translates them.
