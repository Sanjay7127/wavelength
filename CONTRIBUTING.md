# Contributing to Wavelength

Thanks for considering contributing! This document covers how to get set up and the
conventions this project follows.

## Table of Contents

- [Code of Conduct](#code-of-conduct)
- [How Can I Contribute?](#how-can-i-contribute)
- [Development Setup](#development-setup)
- [Project Structure](#project-structure)
- [Coding Guidelines](#coding-guidelines)
- [Commit Guidelines](#commit-guidelines)
- [Pull Request Process](#pull-request-process)

## Code of Conduct

This project and everyone participating in it is governed by our
[Code of Conduct](CODE_OF_CONDUCT.md). By participating, you are expected to uphold this code.

## How Can I Contribute?

### Reporting Bugs

Check existing issues before opening a new one, and include:

- Clear, descriptive title
- Steps to reproduce
- Expected vs. actual behavior
- Device/OS version and app version

### Suggesting Features

Feature requests are welcome — please note that Wavelength is scoped as an **offline** local
library/player. Requests that would require network access, remote catalogs, or any form of
audio acquisition from a source other than the device's own storage are out of scope by design
(see [`AUDIT_REPORT.md`](AUDIT_REPORT.md) for why).

### Code Contributions

1. Fork the repository and branch from `main`
2. Make your changes following the guidelines below
3. Run `flutter analyze` and `flutter test` before opening a PR
4. Submit a pull request against `main`

## Development Setup

### Prerequisites

- Flutter SDK 3.10.0 or higher (developed/verified against Flutter 3.44)
- Android Studio or VS Code with the Flutter extension
- Git

### Getting Started

```bash
git clone https://github.com/YOUR_USERNAME/SpotiFLAC-Mobile.git wavelength
cd wavelength
flutter pub get
flutter run
```

There is no code generation step — providers are hand-written (see
[State Management](#state-management) below) and there is no backend to configure. The app
works fully offline as soon as it has been granted permission to read the device's audio
library.

### Building

```bash
# Debug build
flutter build apk --debug

# Release build
flutter build apk --release
```

### Regenerating the app icon

After changing `assets/branding/icon.png` or `assets/branding/icon_foreground.png`:

```bash
dart run flutter_launcher_icons
```

## Project Structure

See [`PROJECT_STRUCTURE.md`](PROJECT_STRUCTURE.md) for the full, current layout. In short:
`lib/core` (theme/routing/constants/utils), `lib/data` (local db + models), `lib/features/*`
(library, player, settings, onboarding — each with `providers/`, `screens/`, `widgets/`), and
`lib/shared/widgets` (cross-feature UI).

## Coding Guidelines

### General

- Follow [Effective Dart](https://dart.dev/effective-dart)
- Prefer clarity over cleverness; keep functions small and focused
- Only comment on the *why*, not the *what* — well-named code should speak for itself

### Formatting & Linting

```bash
dart format .
flutter analyze
```

Both should be clean before opening a PR.

### State Management

Riverpod, with **hand-written** `Notifier`/`AsyncNotifier` subclasses — no
`riverpod_generator`/`build_runner` code generation in this project. Pattern:

```dart
class MyNotifier extends Notifier<MyState> {
  @override
  MyState build() => MyState();

  // Methods to update state
}

final myProvider = NotifierProvider<MyNotifier, MyState>(MyNotifier.new);
```

### Scope boundary

Because this project's entire reason for existing is to be a *legitimate*, offline-only music
player (see [`ATTRIBUTION.md`](ATTRIBUTION.md)), PRs that add network access for the purpose of
fetching, matching, or downloading audio from any external source will not be accepted,
regardless of the source's legality in isolation. Fetching purely cosmetic metadata (e.g.
optional online album art) is a conversation worth having via an issue first, since it changes
the "never connects to the internet" guarantee described in the README and About screen.

## Commit Guidelines

[Conventional Commits](https://www.conventionalcommits.org/):

```
<type>(<scope>): <description>
```

Types: `feat`, `fix`, `docs`, `style`, `refactor`, `perf`, `test`, `chore`.

Examples:

```
feat(player): add sleep timer end-of-track mode
fix(library): handle songs with null album id
docs: update architecture doc for queue provider
```

## Pull Request Process

1. Update your fork and rebase on `main`
2. Create a feature branch (`feat/...`, `fix/...`)
3. Commit following the guidelines above
4. Push and open a PR against `main`, describing what changed and why

### PR Checklist

- [ ] `flutter analyze` passes with no new issues
- [ ] `flutter test` passes
- [ ] Code follows the conventions above
- [ ] Docs updated if behavior or structure changed
