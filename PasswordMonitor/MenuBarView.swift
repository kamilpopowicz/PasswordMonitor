//
//  MenuBarView.swift
//  PasswordMonitor
//
//  Created by Kamil Popowicz on 26/01/2026.
//

import SwiftUI
import AppKit
import ServiceManagement
import PasswordMonitorCore
import Combine
import UserNotifications

struct MenuBarView: View {
    @EnvironmentObject var appState: AppState
    @EnvironmentObject var themeManager: ThemeManager
    @EnvironmentObject var languageSettings: LanguageSettings
    @EnvironmentObject private var helpRouter: HelpRouter
    @Environment(\.dismiss) private var dismiss

    var onDismissPopover: (() -> Void)? = nil

    @ObservedObject private var notificationManager = NotificationManager.shared
    @ObservedObject private var updateMonitor = PMUpdateMonitor.shared
    @AppStorage("warning_threshold") private var warningThreshold = 7
    @AppStorage(AppModeConfig.advancedModeKey) private var advancedModeEnabled = AppModeConfig.defaultAdvancedMode
    @AppStorage(WorkdayAlertConfig.enabledKey) private var workdayShiftEnabled = WorkdayAlertConfig.defaultEnabled
    @AppStorage(WorkdayAlertConfig.regionKey) private var workdayHolidayRegion = WorkdayAlertConfig.defaultRegion.rawValue
    @AppStorage(WorkdayAlertConfig.extraBufferKey) private var workdayExtraBuffer = WorkdayAlertConfig.defaultExtraWorkdayBuffer

    @State private var isChecking = false
    @State private var lastMenuRefreshAt: Date = .distantPast
    @State private var notificationAuthDenied = false
    @State private var helperServiceStatus: SMAppService.Status = .enabled

    private var currentSeverity: PasswordStatusSeverity {
        guard let info = notificationManager.latestPasswordInfo else { return .healthy }
        let workdayConfig = WorkdayAlertConfig(
            isEnabled: workdayShiftEnabled,
            region: HolidayRegion(rawValue: workdayHolidayRegion) ?? .auto,
            extraWorkdayBuffer: workdayExtraBuffer
        )
        return PasswordExpirationMath.statusSeverity(
            expirationDate: info.expiryDate,
            warningThreshold: warningThreshold,
            workdayConfig: workdayConfig
        )
    }

    private func severityColor(_ severity: PasswordStatusSeverity) -> Color {
        switch severity {
        case .healthy:
            return PMTheme.success
        case .warning:
            return PMTheme.warning
        case .critical:
            return PMTheme.danger
        @unknown default:
            return PMTheme.warning
        }
    }

    var body: some View {
        let shouldPrioritizePasswordChange = currentSeverity != .healthy && canChangePasswordNow

        VStack(alignment: .leading, spacing: PMLayout.sectionSpacing) {
            statusBlock

            VStack(spacing: PMLayout.compactSpacing) {
                if shouldPrioritizePasswordChange {
                    menuButton(LanguageSettings.localizedString("menu_change_password"), role: .primary) {
                        Logger.shared.logLocalized("log_menu_change_password_selected")
                        closePopover()
                        PasswordChangeHelper.requestPasswordChange()
                    }
                    .disabled(!canChangePasswordNow)

                    menuButton(LanguageSettings.localizedString("menu_check_now"), role: .secondary) {
                        checkPasswordNow()
                    }
                    .disabled(isChecking)
                } else {
                    menuButton(LanguageSettings.localizedString("menu_check_now"), role: .primary) {
                        checkPasswordNow()
                    }
                    .disabled(isChecking)

                    menuButton(LanguageSettings.localizedString("menu_change_password"), role: .secondary) {
                        Logger.shared.logLocalized("log_menu_change_password_selected")
                        closePopover()
                        PasswordChangeHelper.requestPasswordChange()
                    }
                    .disabled(!canChangePasswordNow)
                }

                if let destination = activeTroubleshootingAssessment.destination {
                    troubleshootingButton(destination: destination)
                }
            }

            VStack(spacing: PMLayout.compactSpacing) {
                helperStatusRow

                if advancedModeEnabled {
                    HStack(spacing: PMLayout.compactSpacing) {
                        menuButton(LanguageSettings.localizedString("menu_settings")) {
                            presentWindow(id: AppWindowID.settings)
                        }

                        menuButton(LanguageSettings.localizedString("menu_logs")) {
                            presentWindow(id: AppWindowID.logs)
                        }
                    }

                    menuButton(LanguageSettings.localizedString("menu_help_faq"), role: .ghost) {
                        openHelp(destination: .generalFAQ)
                    }
                } else {
                    HStack(spacing: PMLayout.compactSpacing) {
                        menuButton(LanguageSettings.localizedString("menu_settings")) {
                            presentWindow(id: AppWindowID.settings)
                        }

                        menuButton(LanguageSettings.localizedString("menu_help_faq")) {
                            openHelp(destination: .generalFAQ)
                        }
                    }
                }
            }

            Divider()

            HStack(spacing: PMLayout.compactSpacing) {
                menuButton(LanguageSettings.localizedString("menu_about_menubar"), role: .ghost) {
                    presentWindow(id: AppWindowID.about)
                }

                menuButton(LanguageSettings.localizedString("menu_quit"), role: .ghost) {
                    NSApplication.shared.terminate(nil)
                }
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .pmMenuBarPanel()
        .onAppear {
            refreshPasswordStatus(reason: .menuOpen, shouldCheckNotification: true)
            Task {
                await updateMonitor.checkIfNeeded(currentVersion: currentAppVersion, trigger: .menuOpen)
            }
            Task { @MainActor in
                let settings = await UNUserNotificationCenter.current().notificationSettings()
                notificationAuthDenied = (settings.authorizationStatus == .denied)
            }
            Task.detached(priority: .utility) {
                let status = SMAppService.loginItem(identifier: "popo.PasswordMonitorHelperApp").status
                await MainActor.run {
                    helperServiceStatus = status
                }
            }
        }
    }

    @ViewBuilder
    private var checkingBadge: some View {
        if isChecking {
            HStack(spacing: PMLayout.microSpacing) {
                ProgressView()
                    .controlSize(.mini)
                Text(LanguageSettings.localizedString("menu_checking_now"))
                    .font(.caption2)
                    .foregroundColor(PMTheme.textSecondary)
                    .lineLimit(1)
                    .minimumScaleFactor(PMLayout.menuButtonMinimumScale)
            }
            .fixedSize(horizontal: true, vertical: false)
        }
    }

    private var statusBlock: some View {
        VStack(alignment: .leading, spacing: PMLayout.compactSpacing) {
            if let info = notificationManager.latestPasswordInfo {
                let severity = currentSeverity
                let statusColor = severityColor(severity)
                let progress = PasswordExpirationMath.remainingProgress(
                    lastSetDate: info.lastSetDate,
                    expiryDate: info.expiryDate
                )

                HStack(alignment: .center, spacing: PMLayout.compactSpacing) {
                    Text(LanguageSettings.localizedString("menu_password_expires_title"))
                        .font(.caption.weight(.semibold))
                        .foregroundColor(PMTheme.textSecondary)
                        .lineLimit(1)

                    Spacer(minLength: PMLayout.zeroMinLength)

                    checkingBadge
                }

                VStack(alignment: .leading, spacing: PMLayout.microSpacing) {
                    Text(menuBarCountdownText(for: info.expiryDate))
                        .font(.system(size: PMLayout.menuStatusNumberSize, weight: .semibold, design: .rounded))
                        .foregroundColor(statusColor)
                        .pmMultilineText()

                    PMExpiryDateLineView(
                        display: PasswordExpirationMath.expirationDisplay(
                            for: info.expiryDate,
                            locale: languageSettings.locale
                        ),
                        alignment: .leading
                    )
                }

                ZStack(alignment: .leading) {
                    RoundedRectangle(cornerRadius: PMLayout.menuStatusProgressCornerRadius, style: .continuous)
                        .fill(PMTheme.fieldStroke.opacity(PMTheme.progressTrackOpacity))
                    RoundedRectangle(cornerRadius: PMLayout.menuStatusProgressCornerRadius, style: .continuous)
                        .fill(statusColor)
                        .scaleEffect(x: max(0.03, min(1.0, progress)), y: 1.0, anchor: .leading)
                }
                .frame(height: PMLayout.menuStatusProgressHeight)

                Divider()

                HStack {
                    Text(LanguageSettings.localizedString("menu_last_change_title"))
                        .pmMultilineText()
                    Spacer()
                    Text(info.lastSetDate, style: .date)
                }
                .font(.caption)
                .foregroundColor(PMTheme.textSecondary)

                if notificationManager.hasPerformedRefresh && !notificationManager.isDomainAvailable {
                    Text(domainWarningText)
                        .font(.caption)
                        .foregroundColor(PMTheme.danger)
                        .pmMultilineText()
                }
            } else {
                VStack(alignment: .leading, spacing: PMLayout.microSpacing) {
                    HStack(alignment: .center, spacing: PMLayout.compactSpacing) {
                        Text(LanguageSettings.localizedString("menu_check_status"))
                            .font(.headline)
                            .foregroundColor(PMTheme.textSecondary)
                            .lineLimit(1)

                        Spacer(minLength: PMLayout.zeroMinLength)

                        checkingBadge
                    }

                    if notificationManager.hasPerformedRefresh && !notificationManager.isDomainAvailable {
                        Text(domainWarningText)
                            .font(.caption)
                            .foregroundColor(PMTheme.danger)
                            .pmMultilineText()
                    }
                }
            }
        }
        .padding(PMLayout.menuStatusPadding)
        .frame(maxWidth: .infinity, alignment: .leading)
        .pmFieldPanel(
            cornerRadius: PMLayout.fieldCornerRadius,
            fillOpacity: PMTheme.fieldStatusFillOpacity
        )
    }

    private var domainWarningText: String {
        let topics = notificationManager.latestDiagnosticAssessment.uniqueTopics
        if topics.contains(.openDirectoryStuckOffline) {
            return LanguageSettings.localizedString("menu_domain_warning_od_offline")
        } else if topics.contains(.machineNotBoundToDomain) {
            return LanguageSettings.localizedString("menu_domain_warning_not_bound")
        } else if topics.contains(.credentialsExpiredOrAccountLocked) {
            return LanguageSettings.localizedString("menu_domain_warning_creds_expired")
        } else {
            return LanguageSettings.localizedString("menu_domain_warning")
        }
    }

    private var activeTroubleshootingAssessment: DiagnosticAssessment {
        var assessments: [DiagnosticAssessment] = []

        if notificationManager.hasPerformedRefresh || notificationManager.latestDiagnosticAssessment.hasIssues {
            assessments.append(notificationManager.latestDiagnosticAssessment)
        }

        if helperServiceStatus != .enabled {
            assessments.append(
                DiagnosticAssessment(findings: [
                    DiagnosticFinding(topic: .backgroundHelperDisabled, technicalCode: "PM-HLP-001")
                ])
            )
        }

        if notificationAuthDenied {
            assessments.append(
                DiagnosticAssessment(findings: [
                    DiagnosticFinding(topic: .notificationsPermissionDenied, technicalCode: "PM-NTF-001")
                ])
            )
        }

        return DiagnosticAssessment.merging(assessments)
    }

    private func troubleshootingButton(destination: TroubleshootingDestination) -> some View {
        menuButton(
            LanguageSettings.localizedString("menu_troubleshooting"),
            icon: "wrench.and.screwdriver",
            role: .secondary
        ) {
            openHelp(destination: destination)
        }
    }

    private func openHelp(destination: TroubleshootingDestination) {
        helpRouter.prepareNavigation(to: destination)
        presentWindow(id: AppWindowID.help)
    }

    private func closePopover() {
        if let onDismissPopover {
            onDismissPopover()
        } else {
            dismiss()
        }
    }

    private func presentWindow(id: String) {
        closePopover()
        appState.presentWindow(id: id)
    }

    private func menuBarCountdownText(for expiryDate: Date) -> String {
        switch PasswordExpirationMath.menuBarRemainingUnit(until: expiryDate) {
        case .days(let days):
            return LanguageSettings.localizedString("days_remaining %lld", days)
        case .hours(let hours):
            return LanguageSettings.localizedString("unit_hour %lld", hours)
        case .minutes(let minutes):
            return LanguageSettings.localizedString("unit_minute %lld", minutes)
        @unknown default:
            let days = PasswordExpirationMath.daysRemaining(until: expiryDate)
            return LanguageSettings.localizedString("days_remaining %lld", days)
        }
    }

    private var helperStatusRow: some View {
        HStack(spacing: PMLayout.compactSpacing) {
            Circle()
                .fill(helperServiceColor)
                .frame(width: PMLayout.menuStatusIndicatorSize, height: PMLayout.menuStatusIndicatorSize)

            Text(LanguageSettings.localizedString("menu_background_service"))
                .font(.caption)
                .foregroundColor(PMTheme.textSecondary)
                .pmMultilineText()

            Spacer(minLength: PMLayout.zeroMinLength)
        }
        .padding(.horizontal, PMLayout.microSpacing)
    }

    private func menuButton(
        _ title: String,
        icon: String? = nil,
        role: PMButtonRole = .secondary,
        action: @escaping () -> Void
    ) -> some View {
        Button(action: action) {
            HStack(spacing: PMLayout.microSpacing) {
                if let icon {
                    Image(systemName: icon)
                        .imageScale(.small)
                }
                Text(title)
                    .pmMultilineText(alignment: .center)
                    .minimumScaleFactor(PMLayout.menuButtonMinimumScale)
            }
            .frame(maxWidth: .infinity)
        }
        .pmButton(role: role, size: .compact)
    }

    private var helperServiceColor: Color {
        helperServiceStatus == .enabled ? PMTheme.success : PMTheme.danger
    }

    private var currentAppVersion: String {
        Bundle.main.infoDictionary?["CFBundleShortVersionString"] as? String ?? "1.0"
    }

    private func checkPasswordNow() {
        refreshPasswordStatus(reason: .checkNow, shouldCheckNotification: true)
    }

    private func refreshPasswordStatus(reason: NotificationManager.CheckReason, shouldCheckNotification: Bool) {
        let now = Date()
        if isChecking || now.timeIntervalSince(lastMenuRefreshAt) < 1.0 {
            return
        }
        lastMenuRefreshAt = now
        isChecking = true
        Logger.shared.logLocalized("log_menu_refresh_started")
        notificationManager.refreshPasswordStatusLive(
            reason: reason,
            shouldCheckNotification: shouldCheckNotification,
            onResult: { info in
                self.isChecking = false
                Logger.shared.logLocalized("log_menu_refresh_finished")
            },
            onError: { error in
                self.isChecking = false
                Logger.shared.logLocalized("log_menu_refresh_finished")
                Logger.shared.logLocalized("log_menu_check_error %@", String(describing: error))
            }
        )
    }
    
    /// Czy przycisk „Zmień hasło” ma być aktywny
    private var canChangePasswordNow: Bool {
        !updateMonitor.state.isCriticalBlocking
            && notificationManager.hasPerformedRefresh
            && notificationManager.isDomainAvailable
    }
}

class AppState: ObservableObject {
    @Published var launchAtLogin = false
    var windowOpener: ((String) -> Void)?
    private var alertVisible = false
    private var alertObserver: Any?
    private var registeredWindows: [String: ObjectIdentifier] = [:]

    init() {
        alertObserver = NotificationCenter.default.addObserver(
            forName: .passwordAlertVisibilityChanged,
            object: nil,
            queue: .main
        ) { [weak self] notification in
            guard let self else { return }
            let isVisible = (notification.userInfo?["isVisible"] as? Bool) ?? false
            self.alertVisible = isVisible
            self.updateActivationPolicy()
        }
    }

    deinit {
        if let alertObserver {
            NotificationCenter.default.removeObserver(alertObserver)
        }
    }

    func registerWindow(_ window: NSWindow, id: String) {
        window.identifier = NSUserInterfaceItemIdentifier(id)
        let identifier = ObjectIdentifier(window)
        let isNewWindow = registeredWindows[id] != identifier
        registeredWindows[id] = identifier
        updateActivationPolicy()

        if isNewWindow {
            presentWindow(id: id)
        }
    }

    func presentWindow(id: String) {
        if !NSApp.windows.contains(where: { $0.identifier?.rawValue == id }) {
            windowOpener?(id)
        }
        NSApp.setActivationPolicy(.regular)
        NSRunningApplication.current.activate(options: [.activateAllWindows])
        NSApp.activate(ignoringOtherApps: true)
        focusWindow(id: id, remainingAttempts: PMLayout.windowFocusRetryCount)
    }

    func windowBecameVisible(_ window: NSWindow, id: String) {
        window.identifier = NSUserInterfaceItemIdentifier(id)
        presentWindow(id: id)
    }

    func windowStateChanged() {
        updateActivationPolicy()
    }

    func windowWillClose(_ window: NSWindow, id: String) {
        if registeredWindows[id] == ObjectIdentifier(window) {
            registeredWindows.removeValue(forKey: id)
        }
        DispatchQueue.main.async { [weak self] in
            self?.updateActivationPolicy()
        }
    }

    private func updateActivationPolicy() {
        guard let app = NSApp else { return }
        let hasOpenStandardWindow = app.windows.contains { window in
            guard let id = window.identifier?.rawValue,
                  AppWindowID.standard.contains(id),
                  registeredWindows[id] == ObjectIdentifier(window) else {
                return false
            }
            return window.isVisible || window.isMiniaturized
        }
        let hasOpenPasswordChangeWindow = app.windows.contains { window in
            window.identifier?.rawValue == AppWindowID.passwordChange
                && (window.isVisible || window.isMiniaturized)
        }
        let shouldShowDock = hasOpenStandardWindow || hasOpenPasswordChangeWindow || alertVisible
        app.setActivationPolicy(shouldShowDock ? .regular : .accessory)
    }

    private func focusWindow(id: String, remainingAttempts: Int) {
        guard remainingAttempts > 0 else { return }

        if let window = NSApp.windows.first(where: { $0.identifier?.rawValue == id }) {
            moveToActiveScreenIfNeeded(window)
            if window.isMiniaturized {
                window.deminiaturize(nil)
            }
            window.makeKeyAndOrderFront(nil)
            window.orderFrontRegardless()
            NSApp.activate(ignoringOtherApps: true)
            return
        }

        DispatchQueue.main.asyncAfter(deadline: .now() + PMMotion.windowFocusRetryDelay) {
            self.focusWindow(id: id, remainingAttempts: remainingAttempts - 1)
        }
    }

    private func moveToActiveScreenIfNeeded(_ window: NSWindow) {
        let mouseLocation = NSEvent.mouseLocation
        guard let activeScreen = NSScreen.screens.first(where: { NSMouseInRect(mouseLocation, $0.frame, false) }) ?? NSScreen.main else {
            return
        }
        guard window.screen != activeScreen else { return }

        let visibleFrame = activeScreen.visibleFrame
        let frame = window.frame
        let origin = NSPoint(
            x: visibleFrame.midX - (frame.width * PMLayout.centeringMultiplier),
            y: visibleFrame.midY - (frame.height * PMLayout.centeringMultiplier)
        )
        window.setFrameOrigin(origin)
    }
}
