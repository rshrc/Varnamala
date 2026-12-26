# Contributing to Varnamala

Thank you for your interest in Varnamala, a free, open-source app for learning
languages. It teaches 13 languages today: Assamese, Bengali, Gujarati, Hindi,
Kannada, Malayalam, Marathi, Nepali, Odia, Sanskrit, Tamil, Telugu and Urdu.

**Coming next:** Native American, African and New Zealand (te reo Māori)
languages. If you speak one of them, you are exactly who we are looking for.

Varnamala is in very early beta, so things break. Reports are as welcome as code.

## Table of Contents

1. [Code of Conduct](#code-of-conduct)
2. [Ways to Contribute](#ways-to-contribute)
3. [Setting Up the Project](#setting-up-the-project)
4. [Contribution Guidelines](#contribution-guidelines)
5. [Commit Messages](#commit-messages)
6. [Pull Request Process](#pull-request-process)
7. [Feature Requests and Bug Reports](#feature-requests-and-bug-reports)

---

## Code of Conduct

By participating, you agree to uphold our [Code of Conduct](./CODE_OF_CONDUCT.md).
Treat each other with respect and kindness.

## Ways to Contribute

1. **Native speakers**: Check lessons, glosses and recordings in your language,
   or help bring a new one in. Course content is plain JSON and YAML, so you do
   not need to write code. See [docs/course-authoring.md](docs/course-authoring.md).
2. **Reporting bugs**: Tell us what broke, and how.
3. **Suggesting features**: Propose new features or improvements.
4. **Documentation and tests**: Make the project easier to understand and safer
   to change.
5. **Code**: Pick up an open issue, or suggest an idea first.

## Setting Up the Project

### Prerequisites

1. [Flutter](https://docs.flutter.dev/get-started/install)
2. Ruby, for the course and story tools in `tool/`
3. A Firebase project, for sign-in and saved progress:
   [Firebase setup](https://firebase.google.com/docs/flutter/setup)

### Clone and install

```bash
git clone https://github.com/rshrc/Varnamala.git
cd Varnamala
flutter pub get
flutter pub run build_runner build --delete-conflicting-outputs
ruby tool/story_build.rb
```

### Connect Firebase

1. Set up Firebase for each platform as described in the
   [Firebase documentation](https://firebase.google.com/docs/flutter/setup).
2. Add `google-services.json` (Android) and `GoogleService-Info.plist` (iOS) to
   their directories.

### Run the app

```bash
flutter run -d chrome
```

## Contribution Guidelines

### Coding standards

- Follow the patterns in [CLAUDE.md](CLAUDE.md): Provider for state, auto_route
  for navigation, freezed models, one class per file.
- Never hardcode a colour in a widget; read it from the theme.
- Write tests for anything that judges an answer or changes saved progress.

### Formatting and checks

```bash
dart format .
flutter analyze
flutter test
ruby tool/validate_courses.rb
```

## Commit Messages

Releases are generated automatically from commits merged into `main`, so use
[Conventional Commits](https://www.conventionalcommits.org/):

- `fix: correct scoring calculation` creates a patch release (`0.1.0` → `0.1.1`).
- `feat: add a Kannada lesson` creates a minor release (`0.1.0` → `0.2.0`).
- `feat!: replace the course format` creates a major release (`0.1.0` → `1.0.0`).
- A `BREAKING CHANGE:` footer also creates a major release.
- Other prefixes such as `docs:`, `test:`, and `chore:` do not create a release.

Scopes are optional; for example, `fix(lessons): handle empty choices`.

## Pull Request Process

1. Fork the repository and create a branch with a descriptive name:
   ```bash
   git checkout -b feature/your-feature-name
   ```
2. Make your changes and commit them following the guidelines above.
3. Push the branch to your fork.
4. Open a pull request against `main`, describing what changed and why. Link
   the issue it addresses, if there is one.

A maintainer will review it. Please respond to feedback when you can.

## Feature Requests and Bug Reports

Both go in [Issues](https://github.com/rshrc/Varnamala/issues). Search first in
case someone has already raised it.

- **Feature requests**: Describe the feature and why it would help learners.
- **Bug reports**: Say what you did, what you expected and what happened. Add
  your device, browser and language, and a screenshot if you can.

For larger contributions, such as a new language, open an issue first so we
can plan it together.

---

Thank you for helping people learn languages.
