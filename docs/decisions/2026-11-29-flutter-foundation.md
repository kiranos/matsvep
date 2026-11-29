# Flutter client foundation

Use Riverpod for shared asynchronous state, while widgets may keep short-lived visual state locally. Use Drift over SQLite for the offline recipe and plan cache and the durable write outbox. Keep tokens in platform secure storage, separate from SQLite, when authentication is added.

The API client is hand-written, one typed operation at a time, against `api/openapi.yaml`. Each operation gets a contract test that reads the specification and checks its method, path and response shape. No client generator runs, so there is no generator version or regeneration diff gate. This keeps the first client small while the screens are added in separate PRs. A later switch to generated code would pin the generator and verify a clean regeneration in CI.

Flutter 3.50.1 is pinned in CI. Authored UI imports use the standalone `material_ui` package introduced by Flutter; generated localisation code is excluded from static analysis while Flutter's generator still imports deprecated framework delegates. Native Android and Windows platform folders are regenerated with `flutter create`; the Android bootstrap script disables cleartext and adds Internet permission. API origins must be HTTPS. CI uploads unsigned Windows and Android debug builds for every PR. All display strings live in the Swedish and English ARB files, with Swedish as the fallback locale.
