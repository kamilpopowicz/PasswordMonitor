# E2E: Update Notification Flow

Use this checklist when the implementation is ready for final manual end-to-end (E2E) validation.

## Preparation

- Build or install an older version of PasswordMonitor than the release version being tested.
- Confirm that the notification permission is either freshly unprompted or deliberately enabled for PasswordMonitor.
- Confirm that the login item helper is enabled in System Settings (`System Settings → General → Login Items → Allow in Background`).
- Before each test scenario involving cooldowns, reset or record the state of shared update preferences.
- Prepare two signed release manifests: one with `urgency: "normal"` and one with `urgency: "critical"`.

## Normal Update

- Launch the older application build and confirm that the automatic update check detects the newer GitHub Release.
- Verify that a standard macOS notification is displayed for the available update.
- Verify that every visible app window displays a subtle update badge without overlapping existing UI elements: menu bar popover, Settings, Logs, About, and Password Change windows.
- Click the update badge and confirm that it directly starts the verified update flow.
- Click the macOS notification body or action button and confirm that it directly starts the verified update flow.
- Confirm that repeated clicks on the badge or notification do not trigger duplicate downloads or duplicate installer sessions.
- Click "Remind Me Later" and verify that regular update reminders are silenced for 7 days.
- Confirm that the About window still supports manual check, download, verification, installation, and restart.

## Critical Update

- Publish or point the application to a signed manifest with `urgency: "critical"`.
- Launch the older application build and confirm that a time-sensitive macOS notification appears.
- Verify that regular application views are blocked by a persistent critical update banner/view until installation begins or completes.
- Verify that the About / update navigation path remains accessible.
- Verify that password expiration notifications are paused while a critical update is pending installation.
- Confirm that "Remind Me Later" does not hide or dismiss the critical update blocker.
- Click the blocker action button and confirm that it directly starts the verified update flow.
- Simulate an update failure (e.g. network disconnect during download) and confirm that the critical blocker remains in place, the error is visible, and retry is available.
- Complete installation and restart, then confirm that the critical blocker disappears and password expiration notifications resume.

## Helper, Cooldowns, and Errors

- Launch the main application and helper in close succession, then verify that within the in-flight TTL only one process performs the automatic GitHub check.
- Trigger app activation, menu opening, system wake, and helper startup; confirm that successful checks respect the 7-day success cooldown.
- Force a background network error or GitHub API failure and confirm that the error surfaces appropriately in Settings / About.
- Confirm that automatic retries after an error respect the 1-hour failure cooldown.
- Confirm that a freshly downloaded signed manifest candidate is reused for immediate installation.
- Confirm that a cached manifest candidate older than 30 minutes is refreshed before installation.

## Regression

- Confirm that password expiration alerts, snooze, quiet hours, and manual password checks continue to function as expected when no critical app update is pending.
- Confirm that denying notification permissions does not prevent users from updating via the in-app badges or About window.
- Verify both English and Polish copy for normal updates, critical updates, paused notifications, error messages, and update actions.
- Verify badge and blocker rendering across Light, Dark, and Auto system appearance modes.
- Verify that VoiceOver accessibility labels and keyboard focus reach the update actions properly.
