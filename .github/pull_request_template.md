## Summary

<!-- Brief description of what changes this PR introduces and why. -->

## Related Issue

Closes #<!-- issue number -->

## Validation Checklist

- [ ] `python3 scripts/check_theme_guard.py` passes with zero violations
- [ ] `xcodebuild test -project PasswordMonitor.xcodeproj -scheme PasswordMonitorCore -destination 'platform=macOS' CODE_SIGNING_ALLOWED=NO ENABLE_PREVIEWS=NO` passes
- [ ] App builds cleanly in Debug and Release configurations (`CODE_SIGNING_ALLOWED=NO`)
- [ ] PR title follows Conventional Commits format (e.g., `feat: ...`, `fix: ...`, `chore: ...`)
- [ ] No hardcoded UI style metrics used (all metrics reference `PMTheme`, `PMLayout`, or `PMControlMetrics`)
- [ ] No passwords, keychain secrets, or sensitive credentials are logged or exposed
