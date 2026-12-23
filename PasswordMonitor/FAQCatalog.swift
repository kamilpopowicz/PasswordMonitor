//
//  FAQCatalog.swift
//  PasswordMonitor
//
//  Created by Kamil Popowicz on 10/12/2026.
//

import AppKit
import SwiftUI
import PasswordMonitorCore

enum FAQQuickActionKind: String, CaseIterable, Hashable, Sendable {
    case openNotificationSettings
    case openPasswordSettings
    case openLoginItemsSettings
    case openAppSettings
    case openLogs
    case checkPasswordNow

    var titleKey: String {
        switch self {
        case .openNotificationSettings:
            return "help_action_open_notification_settings"
        case .openPasswordSettings:
            return "help_action_open_password_settings"
        case .openLoginItemsSettings:
            return "help_action_open_login_items"
        case .openAppSettings:
            return "help_action_open_app_settings"
        case .openLogs:
            return "help_action_open_logs"
        case .checkPasswordNow:
            return "help_action_check_now"
        }
    }

    var symbolName: String {
        switch self {
        case .openNotificationSettings:
            return "bell.badge"
        case .openPasswordSettings:
            return "key"
        case .openLoginItemsSettings:
            return "gearshape"
        case .openAppSettings:
            return "gearshape.2"
        case .openLogs:
            return "doc.text"
        case .checkPasswordNow:
            return "arrow.clockwise"
        }
    }

    @MainActor
    func perform(
        openWindow: ((String) -> Void)? = nil,
        appState: AppState? = nil
    ) {
        switch self {
        case .openNotificationSettings:
            if let url = URL(string: "x-apple.systempreferences:com.apple.Notifications-Settings.extension"),
               NSWorkspace.shared.open(url) {
                return
            }
            if let fallback = URL(string: "x-apple.systempreferences:com.apple.preference.notifications") {
                NSWorkspace.shared.open(fallback)
            }
        case .openPasswordSettings:
            PasswordChangeHelper.openSystemPasswordSettings()
        case .openLoginItemsSettings:
            if let url = URL(string: "x-apple.systempreferences:com.apple.LoginItems-Settings.extension"),
               NSWorkspace.shared.open(url) {
                return
            }
            if let fallback = URL(string: "x-apple.systempreferences:com.apple.preferences") {
                NSWorkspace.shared.open(fallback)
            }
        case .openAppSettings:
            openWindow?(AppWindowID.settings)
            appState?.presentWindow(id: AppWindowID.settings)
        case .openLogs:
            openWindow?(AppWindowID.logs)
            appState?.presentWindow(id: AppWindowID.logs)
        case .checkPasswordNow:
            NotificationManager.shared.refreshPasswordStatusLive(reason: .checkNow)
        }
    }
}

struct FAQCommandSnippet: Identifiable, Hashable, Sendable {
    let id: String
    let command: String
    let explanationKey: String
    let safetyNoteKey: String
    let followUpKey: String

    init(
        id: String,
        command: String,
        explanationKey: String,
        safetyNoteKey: String,
        followUpKey: String
    ) {
        self.id = id
        self.command = command
        self.explanationKey = explanationKey
        self.safetyNoteKey = safetyNoteKey
        self.followUpKey = followUpKey
    }
}

struct FAQArticle: Identifiable, Hashable, Sendable {
    let topic: TroubleshootingTopicID
    var id: TroubleshootingTopicID { topic }
    var category: TroubleshootingCategory { topic.category }
    let symbolName: String
    let titleKey: String
    let summaryKey: String
    let causeKey: String
    let stepKeys: [String]
    let keywordsKey: String
    let commandSnippet: FAQCommandSnippet?
    let quickActions: [FAQQuickActionKind]

    init(
        topic: TroubleshootingTopicID,
        symbolName: String,
        titleKey: String,
        summaryKey: String,
        causeKey: String,
        stepKeys: [String],
        keywordsKey: String,
        commandSnippet: FAQCommandSnippet? = nil,
        quickActions: [FAQQuickActionKind] = []
    ) {
        self.topic = topic
        self.symbolName = symbolName
        self.titleKey = titleKey
        self.summaryKey = summaryKey
        self.causeKey = causeKey
        self.stepKeys = stepKeys
        self.keywordsKey = keywordsKey
        self.commandSnippet = commandSnippet
        self.quickActions = quickActions
    }

    func matches(query: String) -> Bool {
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return true }

        let searchTokens = [
            LanguageSettings.localizedString(titleKey),
            LanguageSettings.localizedString(summaryKey),
            LanguageSettings.localizedString(causeKey),
            LanguageSettings.localizedString(keywordsKey),
            commandSnippet?.command ?? ""
        ]
        let fullSearchText = searchTokens.joined(separator: " ")
        let terms = trimmed.split(separator: " ").map { String($0) }
        guard !terms.isEmpty else { return true }

        return terms.allSatisfy { term in
            fullSearchText.range(of: term, options: [.caseInsensitive, .diacriticInsensitive]) != nil
        }
    }
}

enum FAQCatalog {
    static let articles: [FAQArticle] = [
        FAQArticle(
            topic: .openDirectoryStuckOffline,
            symbolName: "network.slash",
            titleKey: "faq_od_offline_title",
            summaryKey: "faq_od_offline_summary",
            causeKey: "faq_od_offline_cause",
            stepKeys: [
                "faq_od_offline_step_1",
                "faq_od_offline_step_2",
                "faq_od_offline_step_3",
                "faq_od_offline_step_4"
            ],
            keywordsKey: "faq_od_offline_keywords",
            commandSnippet: FAQCommandSnippet(
                id: "killall-opendirectoryd",
                command: "sudo killall opendirectoryd",
                explanationKey: "faq_od_offline_cmd_explanation",
                safetyNoteKey: "faq_od_offline_cmd_safety",
                followUpKey: "faq_od_offline_cmd_followup"
            ),
            quickActions: [.checkPasswordNow]
        ),
        FAQArticle(
            topic: .vpnOrDomainUnreachable,
            symbolName: "bolt.horizontal.circle",
            titleKey: "faq_vpn_unreachable_title",
            summaryKey: "faq_vpn_unreachable_summary",
            causeKey: "faq_vpn_unreachable_cause",
            stepKeys: [
                "faq_vpn_unreachable_step_1",
                "faq_vpn_unreachable_step_2",
                "faq_vpn_unreachable_step_3"
            ],
            keywordsKey: "faq_vpn_unreachable_keywords",
            commandSnippet: nil,
            quickActions: [.checkPasswordNow]
        ),
        FAQArticle(
            topic: .machineNotBoundToDomain,
            symbolName: "link.badge.plus",
            titleKey: "faq_not_bound_title",
            summaryKey: "faq_not_bound_summary",
            causeKey: "faq_not_bound_cause",
            stepKeys: [
                "faq_not_bound_step_1",
                "faq_not_bound_step_2",
                "faq_not_bound_step_3"
            ],
            keywordsKey: "faq_not_bound_keywords",
            commandSnippet: nil,
            quickActions: [.openLogs]
        ),
        FAQArticle(
            topic: .credentialsExpiredOrAccountLocked,
            symbolName: "lock.slash",
            titleKey: "faq_creds_expired_title",
            summaryKey: "faq_creds_expired_summary",
            causeKey: "faq_creds_expired_cause",
            stepKeys: [
                "faq_creds_expired_step_1",
                "faq_creds_expired_step_2",
                "faq_creds_expired_step_3"
            ],
            keywordsKey: "faq_creds_expired_keywords",
            commandSnippet: nil,
            quickActions: [.openPasswordSettings]
        ),
        FAQArticle(
            topic: .staleCacheOrInvalidData,
            symbolName: "clock.arrow.circlepath",
            titleKey: "faq_stale_cache_title",
            summaryKey: "faq_stale_cache_summary",
            causeKey: "faq_stale_cache_cause",
            stepKeys: [
                "faq_stale_cache_step_1",
                "faq_stale_cache_step_2",
                "faq_stale_cache_step_3"
            ],
            keywordsKey: "faq_stale_cache_keywords",
            commandSnippet: nil,
            quickActions: [.checkPasswordNow, .openLogs]
        ),
        FAQArticle(
            topic: .passwordPolicyViolation,
            symbolName: "shield.lefthalf.filled.trianglebadge.exclamationmark",
            titleKey: "faq_pwd_policy_title",
            summaryKey: "faq_pwd_policy_summary",
            causeKey: "faq_pwd_policy_cause",
            stepKeys: [
                "faq_pwd_policy_step_1",
                "faq_pwd_policy_step_2",
                "faq_pwd_policy_step_3"
            ],
            keywordsKey: "faq_pwd_policy_keywords",
            commandSnippet: nil,
            quickActions: []
        ),
        FAQArticle(
            topic: .currentPasswordOrCredentialsInvalid,
            symbolName: "key.slash",
            titleKey: "faq_pwd_current_invalid_title",
            summaryKey: "faq_pwd_current_invalid_summary",
            causeKey: "faq_pwd_current_invalid_cause",
            stepKeys: [
                "faq_pwd_current_invalid_step_1",
                "faq_pwd_current_invalid_step_2",
                "faq_pwd_current_invalid_step_3"
            ],
            keywordsKey: "faq_pwd_current_invalid_keywords",
            commandSnippet: nil,
            quickActions: [.openPasswordSettings]
        ),
        FAQArticle(
            topic: .passwordChangeFailed,
            symbolName: "exclamationmark.lock",
            titleKey: "faq_pwd_change_failed_title",
            summaryKey: "faq_pwd_change_failed_summary",
            causeKey: "faq_pwd_change_failed_cause",
            stepKeys: [
                "faq_pwd_change_failed_step_1",
                "faq_pwd_change_failed_step_2",
                "faq_pwd_change_failed_step_3"
            ],
            keywordsKey: "faq_pwd_change_failed_keywords",
            commandSnippet: nil,
            quickActions: [.openPasswordSettings, .openLogs]
        ),
        FAQArticle(
            topic: .keychainSyncFailed,
            symbolName: "key.horizontal",
            titleKey: "faq_keychain_sync_title",
            summaryKey: "faq_keychain_sync_summary",
            causeKey: "faq_keychain_sync_cause",
            stepKeys: [
                "faq_keychain_sync_step_1",
                "faq_keychain_sync_step_2",
                "faq_keychain_sync_step_3",
                "faq_keychain_sync_step_4"
            ],
            keywordsKey: "faq_keychain_sync_keywords",
            commandSnippet: nil,
            quickActions: [.openPasswordSettings]
        ),
        FAQArticle(
            topic: .notificationsPermissionDenied,
            symbolName: "bell.slash",
            titleKey: "faq_notif_permission_title",
            summaryKey: "faq_notif_permission_summary",
            causeKey: "faq_notif_permission_cause",
            stepKeys: [
                "faq_notif_permission_step_1",
                "faq_notif_permission_step_2",
                "faq_notif_permission_step_3"
            ],
            keywordsKey: "faq_notif_permission_keywords",
            commandSnippet: nil,
            quickActions: [.openNotificationSettings]
        ),
        FAQArticle(
            topic: .backgroundHelperDisabled,
            symbolName: "gearshape.2",
            titleKey: "faq_helper_disabled_title",
            summaryKey: "faq_helper_disabled_summary",
            causeKey: "faq_helper_disabled_cause",
            stepKeys: [
                "faq_helper_disabled_step_1",
                "faq_helper_disabled_step_2",
                "faq_helper_disabled_step_3"
            ],
            keywordsKey: "faq_helper_disabled_keywords",
            commandSnippet: nil,
            quickActions: [.openAppSettings, .openLoginItemsSettings]
        ),
        FAQArticle(
            topic: .notificationsSuppressedBySchedule,
            symbolName: "moon.fill",
            titleKey: "faq_notif_schedule_title",
            summaryKey: "faq_notif_schedule_summary",
            causeKey: "faq_notif_schedule_cause",
            stepKeys: [
                "faq_notif_schedule_step_1",
                "faq_notif_schedule_step_2",
                "faq_notif_schedule_step_3"
            ],
            keywordsKey: "faq_notif_schedule_keywords",
            commandSnippet: nil,
            quickActions: [.openAppSettings]
        ),
        FAQArticle(
            topic: .updateNetworkOrProxyError,
            symbolName: "arrow.down.circle.dotted",
            titleKey: "faq_update_network_title",
            summaryKey: "faq_update_network_summary",
            causeKey: "faq_update_network_cause",
            stepKeys: [
                "faq_update_network_step_1",
                "faq_update_network_step_2",
                "faq_update_network_step_3"
            ],
            keywordsKey: "faq_update_network_keywords",
            commandSnippet: nil,
            quickActions: [.openLogs]
        ),
        FAQArticle(
            topic: .updateVerificationFailed,
            symbolName: "checkmark.seal",
            titleKey: "faq_update_verification_title",
            summaryKey: "faq_update_verification_summary",
            causeKey: "faq_update_verification_cause",
            stepKeys: [
                "faq_update_verification_step_1",
                "faq_update_verification_step_2",
                "faq_update_verification_step_3"
            ],
            keywordsKey: "faq_update_verification_keywords",
            commandSnippet: nil,
            quickActions: [.openLogs]
        ),
        FAQArticle(
            topic: .updateInstallFailed,
            symbolName: "arrow.down.app",
            titleKey: "faq_update_install_title",
            summaryKey: "faq_update_install_summary",
            causeKey: "faq_update_install_cause",
            stepKeys: [
                "faq_update_install_step_1",
                "faq_update_install_step_2",
                "faq_update_install_step_3"
            ],
            keywordsKey: "faq_update_install_keywords",
            commandSnippet: nil,
            quickActions: [.openLogs]
        ),
        FAQArticle(
            topic: .aiTranslationRequirements,
            symbolName: "sparkles",
            titleKey: "faq_ai_requirements_title",
            summaryKey: "faq_ai_requirements_summary",
            causeKey: "faq_ai_requirements_cause",
            stepKeys: [
                "faq_ai_requirements_step_1",
                "faq_ai_requirements_step_2",
                "faq_ai_requirements_step_3"
            ],
            keywordsKey: "faq_ai_requirements_keywords",
            commandSnippet: nil,
            quickActions: [.openAppSettings]
        ),
        FAQArticle(
            topic: .exportLogsForSupport,
            symbolName: "square.and.arrow.up",
            titleKey: "faq_export_logs_title",
            summaryKey: "faq_export_logs_summary",
            causeKey: "faq_export_logs_cause",
            stepKeys: [
                "faq_export_logs_step_1",
                "faq_export_logs_step_2",
                "faq_export_logs_step_3"
            ],
            keywordsKey: "faq_export_logs_keywords",
            commandSnippet: nil,
            quickActions: [.openLogs]
        )
    ]

    static func article(for topic: TroubleshootingTopicID) -> FAQArticle? {
        articles.first { $0.topic == topic }
    }

    static func filteredArticles(category: TroubleshootingCategory?, query: String) -> [FAQArticle] {
        let base = (category != nil) ? articles.filter { $0.category == category } : articles
        let trimmed = query.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return base }
        return base.filter { $0.matches(query: trimmed) }
    }
}
