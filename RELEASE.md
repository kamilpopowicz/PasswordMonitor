# Release Pipeline

This document covers the maintainer-facing release and update pipeline.

## Version Management

Version configuration is unified across all targets:
- `Config/Version.xcconfig` defines `MARKETING_VERSION` as the single source of truth across all Xcode targets.
- All targets inherit version settings from this configuration file.
- `version.txt` and `.release-please-manifest.json` track the current release version.
- Build numbers (`CURRENT_PROJECT_VERSION`) are computed deterministically during release builds from the SemVer version (`major * 10000 + minor * 100 + patch`).

## PR Conventions and Guard

- All pull requests targeting `main` must adhere to Conventional Commits (e.g., `feat: ...`, `fix: ...`, `chore: ...`).
- The `PR Title Guard` workflow (`pr-title-guard.yml`) validates PR titles on creation, editing, and synchronization for non-draft PRs.
- The `PR Tests` workflow (`pr-tests.yml`) runs Theme Guard checks (`python3 scripts/check_theme_guard.py`) and PasswordMonitorCore unit tests on non-draft PRs.
- This ensures code quality, theme consistency, and that Release Please can correctly determine SemVer version bumps and curate changelog sections.

## Release Please Flow

1. On push/merge to `main`, `release-please.yml` runs using `googleapis/release-please-action@v4`.
2. It tracks commits and maintains a Release PR containing:
   - Version bump in `Config/Version.xcconfig` (via generic extra-files regex markers `x-release-please-start-version`),
   - Version bump in `.release-please-manifest.json`,
   - Updated release notes in `changelog.md`.
3. When the maintainer merges the Release PR into `main`:
   - Release Please creates the git tag immediately (via `force-tag-creation: true`) while keeping the GitHub Release in draft status until assets are attached.
   - Release Please triggers `.github/workflows/release.yml` passing `release_version` and `urgency`.

## Build and Release Signing Pipeline

The `release.yml` workflow executes the release packaging and distribution:

1. **Build Job (`build`)**:
   - Resolves and verifies that the git tag / input version matches `MARKETING_VERSION` from `PasswordMonitor.xcodeproj`.
   - Computes deterministic `BUILD_NUMBER = major * 10000 + minor * 100 + patch` and passes `CURRENT_PROJECT_VERSION="${BUILD_NUMBER}"` to `xcodebuild build`.
   - Runs unit tests for `PasswordMonitorCore`.
   - Builds the application bundle in Release configuration.
   - Ad hoc codesigns and verifies the app bundle.
   - Packages `PasswordMonitor.app.zip` and generates its SHA-256 checksum (`PasswordMonitor.app.zip.sha256`).
   - Extracts release notes from `changelog.md` matching both Release Please (`## [<version>]`, `## <version>`) and legacy (`## PasswordMonitor <version>`) section headings.
   - Uploads intermediate artifacts for the signing job.

2. **Publish Job (`publish`)**:
   - Runs inside the protected GitHub Environment named `release-signing` requiring approval from designated reviewers.
   - Accesses `UPDATE_MANIFEST_PRIVATE_KEY_BASE64` stored securely in the environment.
   - Signs `PasswordMonitor.update-manifest.json` via `scripts/generate_update_manifest.swift` with key `passwordmonitor-2026-05-17` and the specified urgency (`normal` or `critical`).
   - **Atomic / Safe Publish Sequence**:
     - If the release already exists as a draft (created by Release Please):
       1. Uploads the 3 release assets (`PasswordMonitor.app.zip`, `PasswordMonitor.app.zip.sha256`, and `PasswordMonitor.update-manifest.json`) first with `--clobber`.
       2. Edits and publishes the release (`--draft=false --verify-tag`).
     - If creating a new release (e.g. via manual `workflow_dispatch` on an existing tag):
       - Atomically creates the release with all three assets attached in a single command.
     - This guarantees updater clients never see an incomplete release lacking the signed manifest.

## Update Model

The app uses a single in-app update panel centered on the About window.

- Automatic update checks run on app launch, activation, menu open, wake, and helper startup, with shared cooldown and in-flight state to avoid duplicate GitHub traffic.
- Regular updates show a macOS notification and a subtle in-app badge across windows.
- Critical updates show a time-sensitive macOS notification, block regular app views, and pause password-expiration notifications until the app update is installed.
- `About PasswordMonitor...`, `Settings → Check for updates`, the menu-bar update action, update badges, and update notifications all feed the same verified update flow.
- The About window is the detailed place where update status, verification, installation, and background-check errors are surfaced.
- Updates are verified with both SHA256 and a signed manifest before the app bundle is replaced.
