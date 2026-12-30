<p align="center">
  <strong>English</strong> · <a href="README.pl.md">Polski</a>
</p>

<p align="center">
  <img src="PasswordMonitor/Assets.xcassets/AppIcon.appiconset/icon_128@2x.png" width="96" height="96" alt="PasswordMonitor icon" />
</p>

<h1 align="center">PasswordMonitor</h1>

<p align="center">
  Native macOS menu bar app for monitoring Active Directory password expiration, avoiding weekend lockouts, and changing AD passwords with automatic login keychain sync.
</p>

<p align="center">
  <a href="https://github.com/kamilpopowicz/PasswordMonitor/releases"><img src="https://img.shields.io/github/v/release/kamilpopowicz/PasswordMonitor?display_name=tag&sort=semver" alt="Latest Release" /></a>
  <a href="https://github.com/kamilpopowicz/PasswordMonitor/actions/workflows/pr-tests.yml"><img src="https://github.com/kamilpopowicz/PasswordMonitor/actions/workflows/pr-tests.yml/badge.svg" alt="PR Tests CI" /></a>
  <img src="https://img.shields.io/badge/macOS-14.0%2B-0071E3?logo=apple&logoColor=white" alt="Platform: macOS 14.0+" />
  <img src="https://img.shields.io/badge/Swift-5-F05138?logo=swift&logoColor=white" alt="Language: Swift 5" />
  <a href="LICENSE"><img src="https://img.shields.io/github/license/kamilpopowicz/PasswordMonitor" alt="License: MIT" /></a>
  <a href="#installation"><img src="https://img.shields.io/badge/Install-Quick%20Start-2EA043" alt="Install PasswordMonitor" /></a>
</p>

---

<p align="center">
  <img src="docs/assets/en/menubar-showcase.png" alt="PasswordMonitor menu bar popover in Dark Mode (healthy status) and Light Mode (Weekend Guard)" width="760" />
  <br />
  <sub><em>Menu bar popover in Dark Mode (healthy countdown) and Light Mode with Weekend Guard highlighting a Friday expiry in red.</em></sub>
</p>

---

## Key Features

### Expiry Monitoring, Modal Alerts & Weekend Guard

- Live countdown displayed in days, and in hours/minutes when under 24 hours, together with the exact expiration date and day of the week.
- **Weekend Guard & Holiday-Aware Thresholds**: If password expiration falls between Friday 16:00 and Monday 08:00, the weekday is highlighted in bold red. The warning threshold automatically shifts earlier to account for weekends and offline public holidays (`PL`, `DE`, `US`, `UK`, `EU` auto-detected from macOS locale, plus an optional custom extra workday buffer in Advanced mode) so you never get locked out over a long weekend.
- Automatic AD node resolution maps the user's bound Active Directory domain and reads `SMBPasswordLastSet` directly via OpenDirectory.
- Dedicated modal expiration alert with a live `HH:MM:SS` countdown, 3-hour snooze (safely overridden when the scheduled notification time arrives), and built-in step-by-step login keychain sync guidance.

<p align="center">
  <img src="docs/assets/en/alert-keychain-showcase.png" alt="Modal expiration alert with live countdown and Keychain password sync help card" width="800" />
  <br />
  <sub><em>Modal expiration alert showing live countdown with Weekend Guard highlight, alongside the built-in login keychain sync guide.</em></sub>
</p>

### In-App Active Directory Password Change & Keychain Sync

- Change Active Directory and mobile account passwords directly inside the app without opening System Settings or web portals.
- Real-time password strength analyzer with domain policy compliance checks (minimum length, character classes, previous password reuse).
- Pre-flight connection check verifies domain controller availability before opening the change dialog.
- Automatic `login` keychain synchronization updates your local keychain password immediately after a successful AD password change, with safe retry and non-leaking diagnostic codes (`PM-PWD-*`, `PM-KCH-*`).

<p align="center">
  <img src="docs/assets/en/password-change-showcase.png" alt="In-app Active Directory password change dialog with live strength meter and automatic login keychain sync" width="680" />
  <br />
  <sub><em>Native domain password change dialog with real-time strength analysis, policy feedback, and automatic login keychain synchronization.</em></sub>
</p>

### Background Helper, Active Directory & Notification Settings

- Lightweight background agent registered via modern macOS `SMAppService` (`popo.PasswordMonitorHelperApp`) that runs automatic checks on user login, system wake, hourly cadence, and at your configured daily notification time.
- **Simple & Advanced Mode**: Starts in a clean Simple mode (General + Notifications settings, `Settings` and `Help & FAQ` in the menu bar) and lets power users toggle **Advanced mode** in General settings to reveal Active Directory settings, Quiet Hours, custom holiday calendar options, diagnostic logs (`⌘L`), and maintenance tools.
- Read-only bound Active Directory domain detection with configurable maximum password age and warning threshold (default: 7 days).
- Configurable daily notification time, **Quiet Hours** (skips background checks overnight while still honoring the scheduled notification slot), smart alert suppression while the app is active, and a one-click **Test notification** action.

<p align="center">
  <img src="docs/assets/en/settings-showcase.png" alt="Settings in Simple Mode (General with Advanced mode toggle) and Advanced Mode (Notifications with holiday calendar and Quiet Hours)" width="800" />
  <br />
  <sub><em>Settings in Simple Mode (left: General with the Advanced mode toggle) and Advanced Mode (right: Notifications with weekend/holiday threshold shift, custom holiday region, and Quiet Hours).</em></sub>
</p>

### Diagnostic Logs, Privacy & Native macOS Design

- **Built-in Logs Window**: Color-coded real-time diagnostic viewer with severity filters (`All`, `Info`, `Warning`, `Error`, `Debug`), instant search, configurable auto-refresh (`Immediate`, `1 min`, `5 min`), and one-click Finder reveal or export.
- **100% Local & Zero Telemetry**: No remote analytics, tracking, or telemetry of any kind.
- **Security by Design**: Passwords, new password entries, keychain items, and raw directory command outputs are never written to logs or stdout; all logs, locks, and caches use owner-only permissions (`0600` / `0700`).
- Native SwiftUI & AppKit interface supporting Dark Mode, Light Mode, and Auto theme switching, with full English and Polish localization switchable at runtime.

<p align="center">
  <img src="docs/assets/en/logs-showcase.png" alt="Local diagnostic logs window with level filters, auto-refresh controls, and privacy notice" width="800" />
  <br />
  <sub><em>Built-in diagnostic logs viewer with color-coded severity levels, search, auto-refresh controls, and strict no-PII logging.</em></sub>
</p>

### In-App Help, FAQ & Contextual Troubleshooting

- **Built-in Help & FAQ Window (`⌘?`)**: Searchable catalog of 17 troubleshooting topics across Domain & VPN, Password Change & Keychain, Notifications & Background Service, Updates, and General Support — with clear cause explanations, step-by-step instructions, quick actions, and copyable Terminal commands with safety notes.
- **Contextual Troubleshooting Button**: When an issue is detected in the menu bar popover, password change dialog, Settings, or About/Update screens, a **Troubleshooting** action deep-links directly to the exact matching fix (or opens the full FAQ overview when multiple or unrecognized issues occur).
- **Typed Diagnostics (Zero Log Scraping)**: Uses structured diagnostic assessments and failure-path-only probes (`odutil` node state + LDAP SRV reachability) to distinguish a disconnected VPN from a frozen macOS `opendirectoryd` session with zero overhead on healthy checks.

<p align="center">
  <img src="docs/assets/en/help-showcase.png" alt="In-app Help and Troubleshooting window showing matched opendirectoryd offline guide with copyable command and safety note" width="800" />
  <br />
  <sub><em>In-app Help &amp; FAQ window with search, category filters, contextual issue matching, copyable Terminal commands, and safety notes.</em></sub>
</p>

### Cryptographically Verified Auto-Updater

- Direct updates distributed via GitHub Releases with zero external dependencies.
- Every update archive is cryptographically verified against a SHA-256 hash and an Ed25519-signed manifest before replacing the application bundle.
- Dual update urgency: `normal` updates notify subtly via macOS banners and in-app badges; `critical` updates safeguard users by pausing regular views until updated.
- Intelligent background checks with request-scoped in-flight deduplication, daily (24h) success cooldowns, and hourly failure retries.

---

## Requirements

- **Operating System**: macOS 14.0 (Sonoma) or newer.
- **Account Type**: Active Directory mobile account or domain-bound macOS user account for live password expiration queries and in-app password changes.
- **Offline / Remote Behavior**: When away from corporate Wi-Fi or disconnected from VPN, PasswordMonitor continues running, displaying cached expiration data, local logs, and status information. Domain password changes require network connectivity to the domain controller (or VPN).

---

## Installation

### Option 1: Quick Install via Terminal (Recommended)

Run the following command in Terminal to download the latest release and install it into `/Applications`:

```bash
curl -fsSL https://raw.githubusercontent.com/kamilpopowicz/PasswordMonitor/main/scripts/install.sh | bash
```

### Option 2: Manual Download

1. Download `PasswordMonitor.app.zip` and `PasswordMonitor.app.zip.sha256` from the [Latest GitHub Release](https://github.com/kamilpopowicz/PasswordMonitor/releases/latest).
2. (Optional) Verify the archive integrity in Terminal:
   ```bash
   shasum -a 256 -c PasswordMonitor.app.zip.sha256
   ```
3. Unzip `PasswordMonitor.app.zip` and move `PasswordMonitor.app` to your `/Applications` directory.

### Gatekeeper Note

Direct distribution builds are ad-hoc signed. On first launch, macOS Gatekeeper may display a prompt stating that the developer cannot be verified.

To open the app:
- **Right-click** (or Control-click) `PasswordMonitor.app` in `/Applications` → select **Open** → click **Open** in the confirmation dialog.
- Alternatively, remove the quarantine attribute via Terminal:
  ```bash
  xattr -dr com.apple.quarantine /Applications/PasswordMonitor.app
  ```

### Enabling the Background Helper

To ensure automatic background checks and scheduled alerts when the menu bar window is closed:
1. Open **System Settings** → **General** → **Login Items & Extensions**.
2. Under **Allow in Background**, ensure **PasswordMonitor** is enabled.

---

## Troubleshooting & FAQ

<details>
<summary><strong>macOS Gatekeeper blocks opening PasswordMonitor</strong></summary>

Because direct-distribution releases are ad-hoc signed rather than signed with an Apple Developer ID, macOS flags downloaded binaries with a quarantine attribute.
- **Resolution**: Open **System Settings** → **Privacy & Security** → scroll to **Security** → click **Open Anyway**. Alternatively, run:
  ```bash
  xattr -dr com.apple.quarantine /Applications/PasswordMonitor.app
  ```
</details>

<details>
<summary><strong>Connected to VPN, but app still reports no domain connection (PM-AD-002)</strong></summary>

Even when corporate VPN and domain controllers are reachable over the network, macOS `opendirectoryd` can occasionally get stuck after sleep/wake and leave `/Active Directory/<DOMAIN>` nodes `Offline`.
- PasswordMonitor automatically detects this condition on failed AD checks and surfaces a contextual **Troubleshooting** button in the menu bar popover.
- **Resolution**: Restart the frozen macOS Directory Service daemon in Terminal (macOS restarts it automatically within a second without modifying passwords or domain binding):
  ```bash
  sudo killall opendirectoryd
  ```
  Wait 2–3 seconds and click **Check now** in the menu bar popover.
</details>

<details>
<summary><strong>"Domain Unavailable" (PM-PWD-003) when checking or changing password</strong></summary>

Active Directory queries and password modification require direct communication with domain controllers (Kerberos / LDAP / SMB).
- **Resolution**: Connect to your corporate network via office Ethernet/Wi-Fi or start your corporate VPN client. Once connected, click **Check now** in the menu bar popover.
</details>

<details>
<summary><strong>macOS Keychain prompts for the old password after changing it</strong></summary>

When your Active Directory password is changed, macOS maintains a local `login.keychain-db` that must be synchronized with the new password.
- PasswordMonitor automatically updates the default keychain upon successful password change.
- If the keychain was locked during the change (diagnostic `PM-KCH-004`) or required additional authorization (`PM-KCH-005`), open the Keychain sync card from the password confirmation dialog to complete the update, or synchronize via **System Settings → Touch ID & Password**.
</details>

<details>
<summary><strong>Where are application logs stored and how are diagnostic codes used?</strong></summary>

- Application logs are written locally to:
  `~/.password_monitor.log`
- Logs are created with owner-only access permissions (`chmod 0600`) and are never uploaded anywhere.
- Password entries, raw secrets, and sensitive directory payloads are strictly omitted from logs. Failures produce stable diagnostic codes:
  - `PM-AD-001` – `PM-AD-005` / `PM-AD-TIMEOUT`: Active Directory binding, frozen `opendirectoryd` node, VPN/DC reachability, stale cache, or expired credentials
  - `PM-HLP-001` / `PM-NTF-001`: Background helper disabled or macOS notification permission denied
  - `PM-PWD-001`: Current password invalid
  - `PM-PWD-002`: Password does not meet domain complexity policy
  - `PM-PWD-003`: Domain controller unreachable / VPN disconnected
  - `PM-PWD-010`: Password change cancelled or timed out
  - `PM-KCH-001` – `PM-KCH-008`: Keychain access, lock state, or sync status
</details>

---

## Documentation Links

- [CONTRIBUTING.md](CONTRIBUTING.md) — Developer setup, Theme Guard, test instructions, and PR guidelines
- [SECURITY.md](SECURITY.md) — Security policy, vulnerability reporting, updater trust model, and key rotation
- [RELEASE.md](RELEASE.md) — Release automation, Release Please workflow, and manifest signing pipeline
- [changelog.md](changelog.md) — Version history and release notes
- [LICENSE](LICENSE) — MIT License details

---

## License

This project is licensed under the [MIT License](LICENSE). Copyright © Kamil Popowicz.
