# Contributing to PasswordMonitor

Thank you for your interest in contributing to PasswordMonitor! This project is open source under the MIT License.

## Development Requirements

- **macOS**: 14.0 (Sonoma) or newer
- **Xcode**: 15.0 or newer (with macOS SDK 14.0+)
- **Swift**: 5.9+
- **Python**: Python 3.9+ (used by `scripts/check_theme_guard.py`)

## Getting Started

1. Fork the repository on GitHub and clone your fork:
   ```bash
   git clone https://github.com/<your-username>/PasswordMonitor.git
   cd PasswordMonitor
   ```

2. Open the project in Xcode:
   ```bash
   open PasswordMonitor.xcodeproj
   ```

## Building & Testing Locally

Maintainer code-signing certificates are not required for local development. Use `CODE_SIGNING_ALLOWED=NO` to build and run test suites without signing errors.

### Run Theme Guard

Before submitting any UI code, ensure that all views use centralized theme tokens rather than hardcoded magic numbers:

```bash
python3 scripts/check_theme_guard.py
```

### Run Unit Tests

Execute the core test suite from the terminal:

```bash
xcodebuild test \
  -project PasswordMonitor.xcodeproj \
  -scheme PasswordMonitorCore \
  -destination 'platform=macOS' \
  -derivedDataPath /private/tmp/PasswordMonitorLocalDerivedData \
  CODE_SIGNING_ALLOWED=NO \
  ENABLE_PREVIEWS=NO
```

### Build the Application

To build the main app bundle locally in Debug configuration:

```bash
xcodebuild build \
  -project PasswordMonitor.xcodeproj \
  -scheme PasswordMonitor \
  -configuration Debug \
  CODE_SIGNING_ALLOWED=NO
```

## Pull Request Guidelines

### Conventional Commits for PR Titles

We use [Release Please](https://github.com/googleapis/release-please) to automate semantic versioning and changelog generation. The GitHub Actions workflow `PR Title Guard` validates all PR titles against the Conventional Commits specification.

Format: `<type>(<scope>): <short description>` (scope is optional)

Allowed types:
- `feat:` — A new feature (bumps minor version)
- `fix:` — A bug fix (bumps patch version)
- `docs:` — Documentation changes only
- `chore:` — Maintenance tasks, dependencies, tooling
- `refactor:` — Code restructuring that does not fix a bug or add a feature
- `perf:` — Performance improvements
- `test:` — Adding or updating tests
- `ci:` — Changes to CI workflows or release automation

Examples:
- `feat(alerts): add countdown sound preference`
- `fix(keychain): handle status code -25308 when keychain locked`
- `docs: update troubleshooting guide for Gatekeeper`

### Design & Token Hygiene

- **Zero hardcoded layout metrics**: Do not hardcode padding, font sizes, corner radii, or colors directly in views. Always consume centralized design tokens from `PMTheme`, `PMLayout`, and `PMControlMetrics`.
- **Localization**: All user-facing strings must use semantic keys in `.strings` catalogs (supporting both English and Polish).
- **Keep PRs focused**: Address a single concern per pull request to facilitate review and maintain a clean git history.

## Security & Privacy Guidelines

PasswordMonitor handles sensitive account states and interacts with Active Directory and the macOS Keychain:

1. **Never log sensitive data**: Passwords, current passwords, new passwords, keychain items, Active Directory kerberos credentials, email addresses, and raw `dscl` command outputs must never be written to logs or stdout.
2. **Use diagnostic codes**: Operational errors in password change or keychain sync must use stable diagnostic codes (`PM-PWD-*` and `PM-KCH-*`) rather than dumping raw error strings.
3. **Owner-only file permissions**: Any local caches or temporary files created by the app or helper must be restricted to user-only access (`0600` / `0700`).
4. **No external network dependencies**: PasswordMonitor does not include any analytics, tracking, or remote telemetry. The only network call made by the app is checking for signed GitHub Releases via GitHub API.
