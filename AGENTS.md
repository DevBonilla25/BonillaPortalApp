# Repository Guidelines

## Project Structure & Module Organization

This is a Flutter application for Bonilla collaborators. Application code lives in `lib/`. Cross-cutting services, navigation, networking, session state, and reusable widgets belong in `lib/core/`. Business areas are grouped under `lib/features/<feature>/`; newer features follow `data/`, `domain/`, and `presentation/` layers. Keep feature-specific repositories, models, providers, notifiers, pages, and widgets within that feature.

Tests live in `test/` and generally mirror the behavior or component under test. Static images, fonts, JSON fixtures, and videos are under `assets/` and must be registered in `pubspec.yaml`. Platform projects are in `android/`, `ios/`, and `web/`.

## Build, Test, and Development Commands

- `flutter pub get` installs dependencies from `pubspec.lock`.
- `flutter run` launches the app on a selected device or emulator.
- `flutter analyze` applies the analyzer and `flutter_lints` rules.
- `dart format lib test` formats production and test Dart files.
- `flutter test` runs the complete test suite; use `flutter test test/logistics_delivery_flow_test.dart` for one file.
- `flutter build apk` creates an Android release APK.
- `dart run flutter_launcher_icons` and `dart run flutter_native_splash:create` regenerate branded platform assets after configuration changes.

## Coding Style & Naming Conventions

Use Dart's standard two-space indentation and accept `dart format` output. Name files in `snake_case.dart`, types in `UpperCamelCase`, and variables or methods in `lowerCamelCase`. Prefer small widgets and immutable domain models. Keep API access in repositories and state transitions in Riverpod providers/notifiers rather than UI widgets. Follow `analysis_options.yaml`; do not introduce analyzer warnings.

## Testing Guidelines

Use `flutter_test`. Name files `<subject>_test.dart` and group tests by observable behavior. Add unit tests for domain rules and repositories, and widget tests for navigation, state, and critical workflows. Every bug fix should include a regression test when practical. Run `flutter analyze` and `flutter test` before opening a pull request.

## Commit & Pull Request Guidelines

Recent history favors Conventional Commit subjects such as `feat(palets): ...` and `fix(logistics): ...`. Use an imperative, concise subject with an appropriate scope; avoid vague messages. Pull requests should explain the user-visible change, affected features, verification performed, and any configuration or API impact. Link the issue and include screenshots or recordings for UI changes.

## Security & Configuration

Driver maintenance orders open at `logistics/maintenance-order` in the
«Mis órdenes» list. Reuse authenticated logistics Dio for
`/api/v1/driver/maintenance-orders` and its `/options` endpoint. Laravel
identifies the driver and handles Odoo. Mock HTTP in maintenance-order tests
and preserve pending draft UUIDs across retries.

Never commit new credentials, Firebase service-account keys, tokens, or production endpoints. Keep environment-specific values out of source control and document required local setup in the PR without exposing secrets.
