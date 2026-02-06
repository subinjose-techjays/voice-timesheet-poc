# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Build Commands

```bash
# Get dependencies
flutter pub get

# Run the app
flutter run

# Run tests
flutter test

# Run a single test file
flutter test test/widget_test.dart

# Analyze code for issues
flutter analyze

# Format code
dart format .
```

## Architecture

This is a Flutter application targeting iOS, Android, macOS, Linux, Windows, and web platforms. Currently contains the default Flutter counter app template.

- **lib/main.dart** - App entry point with `MyApp` (root MaterialApp widget) and `MyHomePage` (stateful counter demo)
- **test/** - Widget tests using flutter_test
- **pubspec.yaml** - Dependencies and project configuration (Dart SDK ^3.10.7)

Uses `flutter_lints` for static analysis (configured in analysis_options.yaml).

## Feature-first workflow (mandatory)

- **Documentation First:** Every change must be tied to a Feature Spec located at `docs/features/<feature-slug>.md`.
- **Planning:** The Planning phase must involve creating or updating the Feature Spec (defining objective, scope, impacted files, data model, test plan, and rollout).
- **Execution:** Code generation and test creation must explicitly reference requirements defined in the Feature Spec.
- **Branching Strategy:** Use the naming convention `feature/<short_meaningful_name>`.
- **Git Operations:** Use the `gh` CLI for all GitHub operations (PR creation, comments, status checks).

## AI Context Docs

- `docs/ai/architecture.md` - System architecture overview
- `docs/ai/codestructure.md` - Code organization
- `docs/ai/datamodel.md` - Data models and state
- `docs/ai/integrations.md` - External services
- `docs/ai/api-endpoints.md` - API documentation
- `docs/ai/utilities.md` - Helper utilities
- `docs/ai/technical-debt.md` - Known tech debt items
