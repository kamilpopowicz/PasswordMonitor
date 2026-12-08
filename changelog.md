# Changelog

## [1.12.0](https://github.com/kamilpopowicz/PasswordMonitor/compare/v1.11.0...v1.12.0) (2026-12-08)


### Added

* **expiry:** show expiration date and weekday highlight ([7cd2787](https://github.com/kamilpopowicz/PasswordMonitor/commit/7cd2787d9dd143d3fa516b91bcad59319d85581c))


### Fixed

* **menubar:** fix popover gap, outer frame, and checking flicker ([#68](https://github.com/kamilpopowicz/PasswordMonitor/issues/68)) ([4b8290b](https://github.com/kamilpopowicz/PasswordMonitor/commit/4b8290b9d0a43f3919952cb24ad9342dc9c10b72))


### Changed

* migracja z @Observable do ObservableObject i naprawa lokalizacji ([6d6815a](https://github.com/kamilpopowicz/PasswordMonitor/commit/6d6815a9d58bc713b57376edfe8800fdaf411092))


### Maintenance

* **main:** release 1.10.0 ([#70](https://github.com/kamilpopowicz/PasswordMonitor/issues/70)) ([3311583](https://github.com/kamilpopowicz/PasswordMonitor/commit/331158395f9184a392a001970e03e3510831f95a))
* **main:** release 1.11.0 ([8e63a62](https://github.com/kamilpopowicz/PasswordMonitor/commit/8e63a62b37deac3f381e6478b28f201ea77ab240))
* **main:** release 1.11.0 ([bc94e16](https://github.com/kamilpopowicz/PasswordMonitor/commit/bc94e16f342b24c44e330d79df51144a1c5fbb37))
* **release:** automate versioning with Release Please ([d2bbfe7](https://github.com/kamilpopowicz/PasswordMonitor/commit/d2bbfe77c0973f07d4f6ae84e74eee504519c5c6))

## [1.11.0](https://github.com/kamilpopowicz/PasswordMonitor/compare/v1.10.0...v1.11.0) (2026-12-08)


### Added

* **expiry:** show expiration date and weekday highlight ([7cd2787](https://github.com/kamilpopowicz/PasswordMonitor/commit/7cd2787d9dd143d3fa516b91bcad59319d85581c))


### Fixed

* **menubar:** fix popover gap, outer frame, and checking flicker ([#68](https://github.com/kamilpopowicz/PasswordMonitor/issues/68)) ([4b8290b](https://github.com/kamilpopowicz/PasswordMonitor/commit/4b8290b9d0a43f3919952cb24ad9342dc9c10b72))


### Changed

* migracja z @Observable do ObservableObject i naprawa lokalizacji ([6d6815a](https://github.com/kamilpopowicz/PasswordMonitor/commit/6d6815a9d58bc713b57376edfe8800fdaf411092))


### Maintenance

* **main:** release 1.10.0 ([#70](https://github.com/kamilpopowicz/PasswordMonitor/issues/70)) ([3311583](https://github.com/kamilpopowicz/PasswordMonitor/commit/331158395f9184a392a001970e03e3510831f95a))
* **release:** automate versioning with Release Please ([d2bbfe7](https://github.com/kamilpopowicz/PasswordMonitor/commit/d2bbfe77c0973f07d4f6ae84e74eee504519c5c6))

## [1.10.0](https://github.com/kamilpopowicz/PasswordMonitor/compare/v1.9.3...v1.10.0) (2026-12-08)


### Added

* **expiry:** show expiration date and weekday highlight ([7cd2787](https://github.com/kamilpopowicz/PasswordMonitor/commit/7cd2787d9dd143d3fa516b91bcad59319d85581c))


### Fixed

* **menubar:** fix popover gap, outer frame, and checking flicker ([#68](https://github.com/kamilpopowicz/PasswordMonitor/issues/68)) ([4b8290b](https://github.com/kamilpopowicz/PasswordMonitor/commit/4b8290b9d0a43f3919952cb24ad9342dc9c10b72))


### Maintenance

* **release:** automate versioning with Release Please ([d2bbfe7](https://github.com/kamilpopowicz/PasswordMonitor/commit/d2bbfe77c0973f07d4f6ae84e74eee504519c5c6))

## Changelog

All notable changes to this project will be documented in this file.

## Unreleased

### Added
- Dashboard UX implementation contract for the 2.0 self-service direction, separating app destinations, service modules, dashboard tiles, and motion rules.
- Formal future-module runtime contract for `hrPortal` and `networkDrives`:
  - runtime/auth/connectivity states,
  - presentation modes and allowed actions,
  - deterministic state-to-severity mapping,
  - placeholder snapshots for stable UI bootstrap before backend integration.
- Contract integrity validator for service modules to catch mapping/action drift early.
- Stable localization keys for dashboard module status messages (`statusKey`) consumed by UI adapters.
- `docs/dashboard-ux-implementation-contract.md` as the canonical implementation-facing UX contract.
- `docs/task8-penpot-verification-report.md` as an operational proof artifact for Penpot canonical-board verification.

### Changed
- Neutralized `loading` module severity (`loading -> healthy`) to avoid warning-color semantics for non-error states.
- Moved dashboard module status copy out of Core runtime models into UI localization resources (`Localizable.xcstrings`) via adapter mapping.
- Synchronized Penpot canonical boards/component naming with the final 2.0 semantic model and completed canonical-board verification (instance-only + naming policy pass).
- Added formal Task 8 verification workflow states (`ready_for_verify`, `verified_complete`, `blocked_mcp`) in contract documentation.

### Tests
- Added dedicated regression tests for:
  - severity thresholds,
  - dashboard tile layout anchors/radii invariants,
  - reduce-motion defaults,
  - destination and tile color maps,
  - tile-to-service-module mapping,
  - service-module destination mapping,
  - presentation contract coverage,
  - placeholder snapshot coverage,
  - stable status localization key mapping,
  - service-module contract integrity validation.

### Deferred / Rejected (2.0 scope boundaries)
- Rejected for this cycle: full free-form bubble physics as a hard runtime requirement; 2.0 keeps deterministic anchors, scales, and motion bounds.
- Deferred: production backend/API integration for `hrPortal` and `networkDrives` (current state is formal placeholder contract only).
- Deferred: separate top-level navigation destinations for `hrPortal` and `networkDrives`; in 2.0 they remain Home-dashboard modules.
- Rejected for this cycle: localization/user-facing copy stored in Core contract models (moved to UI localization layer by design).

## PasswordMonitor 1.9.3

### Added
- Added automatic GitHub Release update checks from the main app and helper on launch, activation, menu open, wake, and helper startup.
- Added signed-manifest urgency support (`normal` / `critical`) and a `--urgency normal|critical` option to the manifest generator.
- Added macOS notifications for regular and critical app updates.
- Added subtle in-app update badges across app windows, with badge and notification clicks starting the update flow directly.
- Added a critical-update blocker that keeps the update path available while pausing password-expiration notifications until the critical update is installed.
- Added shared update notification state for cross-process cooldowns, in-flight checks, pending install requests, remind-later state, and background error visibility.
- Added a dedicated E2E checklist for the update notification flow in `docs/e2e-update-notification-flow.md`.

### Changed
- Changed background update failures to preserve visible error context and retry after an hourly failure cooldown instead of silently hiding the problem.
- Changed user-triggered update installs to reuse fresh signed manifest candidates and refresh stale candidates before installation.
- Changed regular update reminders so `Remind later` suppresses regular update prompts for 7 days, while critical updates ignore that suppression.
- Updated documentation for the new automatic, notification-driven update model.

### Tests
- Added core regression coverage for manifest urgency decoding, automatic-check cooldowns, failure retry cooldowns, in-flight check claims, pending install requests, candidate freshness, and fresh manifest reuse.

## PasswordMonitor 1.9.2
- Added the in-app AD/mobile password change flow for issue #6 using OpenDirectory.
- Added inline validation, password strength feedback, stable `PM-PWD-*` diagnostic codes, mapped domain policy errors, and a System Settings fallback.
- Domain policy failures now distinguish too-short, too-long, missing-letter, missing-digit, change-too-soon, and unspecified policy rejection outcomes with dedicated user messages and diagnostic codes.
- Added automatic login-keychain password synchronization after a successful AD password change, with safe retry, partial-success states, and stable `PM-KCH-*` diagnostics.
- Added persistent success/error result panels so the password-change window reports AD, keychain-sync, and refresh outcomes without closing automatically.
- Wired password-change requests from the menu bar, live alerts, test notifications, and the login item helper.
- Fixed the password change window size and Dock/Cmd+Tab activation behavior.
- Standardized window activation so Settings, Logs, About, and AI Requirements open in front and remain available through Dock/Cmd+Tab while open or minimized.
- Fixed the menu bar **Change password** action so it is available whenever the domain is reachable, regardless of remaining password lifetime.
- Standardized menu bar window-opening actions so the popover closes before Settings, Logs, About, or the password-change flow opens.
- Improved password-change failure UX with more readable result banners and better current-password rejection mapping for AD/OpenDirectory responses.
- Added recent-change context for generic domain policy failures so likely minimum-age rejections are explained clearly.
- Fixed scheduled/helper alert handoff so **Change password** activates the main app before showing the in-app password window.
- Hardened local logging:
  - app/helper writes, reads, clearing, and rotation now share an inter-process file lock,
  - active, rotated, lock, and exported logs use owner-only `0600` permissions,
  - Release builds no longer mirror app logger entries to stdout,
  - control characters are escaped to prevent NUL corruption and log-line injection,
  - raw `dscl` output, raw `dscl` stderr, exact AD paths, password values, and keychain secrets are not logged,
  - uninstall cleanup now removes active, rotated, and lock log files.

## PasswordMonitor 1.9.1
- Fixed Dock activation so clicking the Dock icon no longer opens the menu bar panel as the main window.
- Restored fixed visual margins while keeping Settings, Logs, About, and AI Requirements windows resizable.
- Improved responsive wrapping for long localized UI text and adaptive action rows.
- Cleaned up Release build warnings in localization retry and log refresh code.

## PasswordMonitor 1.9.0
- Fixed the menu bar popover container so no extra background strip appears above it.
- Fixed Logs rendering and scroll follow behavior.
- Clarified password-status logging when Active Directory is unavailable and cached data is used.
- Show an unavailable-domain warning in the menu bar when no password data can be loaded.

## PasswordMonitor 1.8.9
- Fixed shared button hit areas so clicking anywhere inside a styled button triggers the action, not only the text label.

## PasswordMonitor 1.8.8
- Version-only release for verifying automatic app launch after the fixed in-app updater flow.

## PasswordMonitor 1.8.7
- Fixed relaunch after in-app updates by opening the replaced app bundle from a detached relaunch process.
- Updated the install script to register and open the installed app automatically after copying it to `/Applications`.

## PasswordMonitor 1.8.6
- Version-only release for verifying the fixed framework-symlink updater install flow.

## PasswordMonitor 1.8.5
- Fixed updater validation so standard macOS framework symlinks are accepted while unsafe symlinks remain blocked.

## PasswordMonitor 1.8.4
- Version-only release for verifying the fixed in-app updater install flow.

## PasswordMonitor 1.8.3
- Fixed the custom updater extraction step so install no longer fails with `ditto --keepParent only works with -c`.

## PasswordMonitor 1.8.2
- Tightened theme guard coverage for UI literals:
  - centralized zero spacing, zero spacer minimum length, visible/hidden opacity, and default window minimum-size tokens,
  - aligned Settings, Logs, AI Requirements, and About on the shared fixed `660 x 620` window size,
  - made the menu bar About label omit the ellipsis without changing the app menu About label.
- Restored the app icon in the menu bar and About window through a shared icon provider.
- Fixed menu bar navigation so Settings, Logs, and About open in front on the active screen instead of behind other windows.
- Reworked Logs controls into a fixed-width, multi-row layout that fits the shared window size without clipping.
- Added theme guard coverage for shared window content containers and footer hosts so card widths and copyright placement stay aligned across windows.
- Refined the menu bar popover so it matches the app UI instead of default macOS button styling:
  - removed the duplicate update check entry point from the menu bar,
  - grouped password status, primary actions, settings/logs, and footer actions,
  - moved About next to Quit in the footer.
- Improved the About window:
  - uses a fixed, non-resizable window size without unnecessary scroll content,
  - uses the shared theme card system without the previous custom icon tile,
  - activates the app properly when opened from an accessory/menu bar context.
- Restored useful Logs diagnostics:
  - the app no longer deletes the log file during normal termination,
  - Logs reloads on open and keeps follow-latest behavior working with manual refresh.
- Fixed the Swift 6 compatibility warning for `PMCustomBundle` by restating inherited `@unchecked Sendable` conformance.

## PasswordMonitor 1.8.1
- Fixed the release pipeline after the first auto-update release attempt:
  - builds now compile on the current GitHub Actions Xcode image without requiring FoundationModels APIs that are unavailable there,
  - the update manifest signing key was rotated to `passwordmonitor-2026-05-17`,
  - this version is intentionally released under a new tag because `v1.8.0` was created before the final CI fixes.

## PasswordMonitor 1.8.0
- Added a GitHub Actions release pipeline for tagged releases:
  - validates the tag version against `MARKETING_VERSION`,
  - automatically creates the `v<MARKETING_VERSION>` tag from `main` when the version has no tag yet,
  - runs core tests and a release build,
  - ad hoc signs the app bundle,
  - zips the `.app`, computes SHA256, and signs the update manifest,
  - publishes the release assets to GitHub Releases,
  - runs the signing step in a protected `release-signing` environment with required reviewers,
  - uses a signing key ID so future key rotation is explicit,
  - keeps both the old and new update signing keys trusted during rotation.
- Replaced Sparkle-based updates with a custom GitHub Releases updater:
  - checks `releases/latest`,
  - compares the remote version with `CFBundleShortVersionString`,
  - downloads only the expected `.app.zip` and signed manifest assets,
  - verifies the manifest signature with an embedded public key,
  - verifies SHA256 before installation,
  - stages extraction on the same volume and rejects zip-slip / symlink payloads,
  - performs a guarded bundle swap and relaunch from the shared update panel.
- Centralized the UI into a single About window update panel:
  - Settings, the menu bar, and the app menu all open About for update actions,
  - opening About alone does not trigger a check,
  - clicking `Check for updates` in any entry point sends the request to the same panel.
- Added a Settings `Updates` section with current version and a `Check for updates` entry point that forwards to About.
- Added core tests for semantic version ordering, archive path validation, symlink rejection, and manifest signature verification.

## PasswordMonitor 1.7.2
- `Delete app` now also unloads and removes the legacy `com.company.password-monitor` LaunchAgent plus its shell/log artifacts, preventing old pre-login-item installs from continuing to fire alerts after the app is removed.
- Added cleanup coverage and stronger uninstall behavior: `Delete app` now unregisters and terminates the helper, removes main/helper/shared preferences, and deletes app/helper user data paths.
- Added unit tests for stale helper selection, duplicate helper filtering, and uninstall cleanup paths.
- Main app and helper now clean up stale helper processes from older app bundles so an old login item cannot keep firing duplicate scheduled alerts after an update.
- Main app periodic timer no longer emits `scheduledTime`; scheduled notifications are owned by the helper only, and bare scheduled live refreshes without a helper `requestID` are rejected.
- Split notification evaluation from live refresh so `scheduledTime` no longer re-enters the same decision path after helper refresh completes.
- Main app periodic notification timer now bails out when the helper process is actually running, so `scheduledTime` is owned by one process instead of being evaluated twice through an unreliable service-status check.
- Added an in-process scheduledTime slot guard so the same slot cannot be handled twice by the same helper session even if a second callback slips through after the first alert.
- Scheduled `scheduledTime` refreshes now perform exactly one explicit notification decision in the helper after the live refresh completes, instead of letting `NotificationManager` auto-check and then re-enter the same slot again through a second callback.
- Prevented duplicate helper alerts for the same expiration cycle:
  - settings changes now only sync configuration and reschedule the next check,
  - scheduled refreshes are deduplicated in the helper so the same scheduled slot does not re-enter the alert flow twice and the same `expirationDate` does not re-present twice in a short window,
  - the `scheduledTime` decision now claims the slot before any live refresh so a second callback for the same slot cannot reach the alert path,
  - helper live refresh and notification decision now share one request-scoped identifier so the same refresh cannot re-enter the alert path through a second callback,
  - alert presentation now keeps a short-lived duplicate guard for the same `expirationDate`,
  - automatic alerts are suppressed while `PasswordMonitor.app` is active.
- Restored user-intent semantics for manual verification (issues #34/#30/#29 follow-up):
  - `checkNow` again bypasses the `shownToday` gate so a manual "Check now" always surfaces the latest state, even if an alert already fired earlier today,
  - manual/`checkNow` still displays the alert despite active snooze, but no longer clears the snooze state globally (automatic/scheduled checks keep respecting the existing snooze window).
- Scheduled notification moment now overrides both the `shownToday` gate and an active snooze:
  - if an alert already fired earlier today, the scheduled hour still triggers another one,
  - if snooze is active until, e.g., 10:01 and the scheduled hour is 09:30, the alert fires at 09:30,
  - the old snooze state is cleared at that moment so any new snooze starts fresh from the scheduled trigger.
- Updated unit coverage: `testScheduledNotificationsBypassActiveSnooze` asserts scheduled triggers are not suppressed by snooze.
- Ensure the helper process is actually running after registration: main app now launches the embedded helper via `NSWorkspace.openApplication` when `SMAppService` reports enabled but the process is not alive (previously `.status == .enabled` only meant "registered for next login", so scheduled alerts never fired until logout/restart).
- Cross-process settings consistency (main app ↔ helper):
  - main app now mirrors saved settings to the shared suite `popo.PasswordMonitor` (values previously lived only in the main app's own `UserDefaults.standard` plist, so the helper process never saw user-changed thresholds or notification time),
  - save/reset now posts `HelperForceRefresh` distributed notification so the helper immediately re-syncs via `syncSharedSettings` and re-schedules the next notification moment,
  - helper now logs a full settings snapshot after every `syncSharedSettings` (so log diagnostics show exactly what the helper is operating on),
  - main app logs a full settings snapshot at launch (`Settings loaded at launch: ...`) instead of only the notification hour.
- Settings logging discipline:
  - removed `.onChange` logs for notification time / quiet hours (they fired on every UI tick before Save and created misleading log noise),
  - added a single `Settings saved: ...` log with a diff of changed keys only, emitted from the Save path,
  - removed the redundant load-time log for the notification hour (replaced by the full startup snapshot above).
- Helper process no longer runs the periodic 60-second `checkTimer` from `NotificationManager.startCheckingForNotificationTime`:
  - the helper has its own one-shot scheduled timer plus wake observer in `HelperAppDelegate`,
  - the extra periodic timer was duplicating every `Notification check: reason=automatic` log entry and reading stale `UserDefaults` between `syncSharedSettings` ticks.

## PasswordMonitor 1.7
- Fixed duplicate alert behavior after wake/manual check by removing runtime bypasses of:
  - `shownToday` gate for `checkNow`,
  - active snooze for `manual/checkNow`.
- Hardened startup domain state for notifications and password-change action:
  - domain is treated as unavailable until a refresh confirms connectivity.
- Updated alert countdown presentation to a strict two-line format:
  - line 1: day count only,
  - line 2: `HH:mm:SS` only.
- Menubar password-change action now requires confirmed domain availability.

## PasswordMonitor 1.6.0
- Reworked AI localization safety pipeline so low-quality outputs are rejected instead of rendered in UI:
  - placeholder integrity checks (`%@`, `%lld`, `%%`, `stringsdict` plural forms),
  - rejection of raw key-looking outputs (for example `alert_title_*`, `menu_*`),
  - rejection of PH marker leaks (`[PH_0]`, `[[PH_0]]`, `{PH_0}`, variants),
  - prompt-echo rejection (for example “Translate UI text key …”),
  - automatic fallback to base English when custom value is unsafe or empty.
- Added translation retry policy per key (up to 3 attempts in a single translation pass).
- Added persistent queue of problematic localization keys in user Application Support custom localization files.
- Added deferred self-heal retry of problematic keys:
  - once, 1 hour after translation completes,
  - once per app launch day (startup retry), no hourly background loop.
- Added manual retry control in `Settings → Language Assist` next to detect/permissions actions:
  - retries only queued problematic keys,
  - shows attempt/fixed/remaining status in Language Assist message.
- Hardened runtime localization fallback in alert/logger/menu paths so broken custom values are replaced by safe base text.
- Added dedicated menu check reason (`checkNow`) to support stronger manual verification from menubar “Check now”:
  - bypasses `shownToday` gate,
  - bypasses active snooze,
  - bypasses quiet-hours suppression.
- Preserved language-agnostic architecture: no language-specific hardcoded dictionaries/overrides for FR/DE/ES.

## PasswordMonitor 1.5.8
- Revamped Logs view with a Console.app-style toolbar, improved multi-line selection, and reliable live updates.
- Added in-window auto-refresh modes for Logs (immediate, 1 minute, 5 minutes) and default follow-latest behavior.
- Added AI language detection actions (on-device), permissions checklist window, and system-language prompt on launch.

## PasswordMonitor 1.5.4
- AD domain resolver now matches the system’s FQDN against the available DSCL nodes so manual checks succeed with the read-only value shown in Settings.
- NotificationManager suppresses repeated “Brak daty wygaśnięcia hasła” logs and keeps the cached expiration date ready for future checks, ensuring helper/menu retries don’t spam AD.
- SMBPasswordLastSet parsing now selects the newest timestamp when multiple entries are returned (e.g., when reading via Search).
- Helper now checks cached expiration data on launch and wake so notifications can appear even when the main app is closed.
- Wake observer now uses NSWorkspace’s notification center to ensure it fires for the login item.
- Helper now resolves localized alert strings from the host app bundle so button labels render correctly.
- Menu bar now only shows “domain unavailable” after a real refresh attempt and disables “Zmień hasło” when the domain is confirmed unavailable.
- Prevented duplicate alerts by skipping automatic checks in the main app when the helper login item is enabled and by avoiding alert checks on menu open.
- Added resolver matching tests for the new node-selection logic and updated QA guidance to record the automated `xcodebuild test` run despite DerivedData permission warnings.

## PasswordMonitor 1.5.5
- Added shared, persisted notification state so snooze and “shown today” survive relaunch and stay consistent between main app and helper.
- Live-checks now run before alerts and menu opens, with a 30s timeout and cache fallback to avoid blocking.
- Offline domain alerts now disable “Change password”, allow snooze in urgent cases, and show a VPN message.
- Added 1-hour recheck scheduling for urgent expirations and offline snooze flows.

## PasswordMonitor 1.5.6
- Added explicit menu refresh start/finish logs to confirm live-check timing.
- Reduced duplicate helper settings sync on launch.

## PasswordMonitor 1.5.7
- Debounced menu refresh to prevent back-to-back live checks when the menu opens.

## PasswordMonitor 1.5.3
- Reduced AD query volume by throttling auto-refreshes, deduplicating in-flight requests, and relying on cached results when cooldown is active.
- Helper now only refreshes on wake or the configured notification time.
- Settings show the system domain in read-only mode, with the value pulled from macOS’s Users & Groups configuration.

## PasswordMonitor 1.5.2
- Centralized password-status refresh so the app, helper, menu bar, and scheduled checks use the same fetch/update/alert path.
- Fixed the menu bar open path so opening the menu no longer behaves like a manual alert trigger.
- Updated quiet-hours and snooze behavior so manual checks and the configured notification time can intentionally break through, while automatic background checks still stay quiet.
- Fixed the test alert so `Zakończ test` closes the test window correctly.
- Cleaned up Polish and English UI copy for helper refresh and quiet-hours descriptions.

## PasswordMonitor 1.5.1
- Fixed a day-count mismatch where the menu bar could show stale `days remaining` while the alert used the live expiry date.
- Unified remaining-day calculations so the menu bar, alert, cache fallback, and warning logic all use the same expiry-date-based path.
- Added regression coverage for cache reloads and shared day-count calculation.

## PasswordMonitor 1.5
- Restored the login-item helper as a real background path that checks password expiry even when the main app is closed.
- Added helper refresh scheduling for launch, wake, hourly checks, and the configured notification time.
- Added editable quiet hours to reduce unnecessary background AD queries overnight.
- Added a debug-only manual helper refresh action in Settings.
- Fixed the alert threshold so blocking password alerts only appear at the configured warning threshold or below.
- Added smoke-test documentation and unit coverage for helper scheduling and quiet-hours logic.

## PasswordMonitor 1.4
- Unified window panel styling and minimum size across app windows.
- Fixed menu bar window layout alignment.
- Added host/domain masking for logs.
- Improved notification/snooze stability and cleanup.
- Added core test target with coverage for cache, parsing, and notifications.

## PasswordMonitor 1.3
- Added app-wide theme switching with improved performance and a transition loader.
- Unified button styling and disabled-state visuals.
- Improved Logs rendering during theme changes to avoid heavy UI stalls.
- Minor localization catalog cleanup.

## PasswordMonitor 1.2
- Added in-app reset and delete actions for settings and app data.
- Fixed helper toggle behavior on Save to prevent unwanted UI reopen.
- Added immediate password check after domain change.
- Added localization check script to the build pipeline.

## PasswordMonitor 1.1
- Added privacy-first logging with PII masking (usernames, domains, paths, emails).
- Added Minimal Logging mode (debug logs disabled by default).
- Added privacy copy in Logs view and helper background explanation in Settings.
- Removed hardcoded AD domain from build; domain is now user-configured only.
- Updated menu bar icon handling and app icon assets.
- Added live log viewer with search, filters, and auto-scroll improvements.
- Added `Cmd+L` shortcut for Logs window.
- Simplified entitlements to the minimum required set.
- UI polish: log layout consistency and copyright footer.
- General stability fixes and localization polish.

## PasswordMonitor 1.0
- Menu bar app that checks password expiration and shows alerts.
- Background helper for scheduled checks at a chosen time.
- Settings for AD domain, password age, and warning threshold.
- Basic localization (English, Polish).
