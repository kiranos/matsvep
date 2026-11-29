# Matsvep Flutter app

One Flutter codebase targets Windows and Android. The native platform folders are generated from the pinned Flutter SDK and are not tracked because they have no app-specific code.

Use Flutter 3.50.1 and run these commands from `app/` on Windows:

```powershell
flutter config --enable-windows-desktop
flutter create --project-name matsvep --platforms=android,windows .
dart tool/configure_android.dart
flutter pub get
flutter gen-l10n
flutter analyze
flutter test
flutter run -d windows
```

Use `flutter build apk --debug` for an unsigned Android test build. CI publishes the Windows debug build and Android debug APK as artifacts on every pull request. No signing material belongs in this repository.

The API origin is `https://backend.geeklove.se` by default. Override it at build time with `--dart-define=API_BASE_URL=https://your-host.example`; the client refuses HTTP. The Android bootstrap step grants Internet access but explicitly disables cleartext traffic. Never log access tokens, refresh tokens, or request bodies containing them.

All app display text comes from `lib/l10n/app_sv.arb` and `app_en.arb`; Swedish is the fallback locale. The API client follows `../api/openapi.yaml`. Add each endpoint with an operation-level contract test before using it in a screen. Server responses carry English codes and parameters; the app translates them.
