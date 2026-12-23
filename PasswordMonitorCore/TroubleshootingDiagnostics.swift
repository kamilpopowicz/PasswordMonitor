import Foundation

public enum TroubleshootingCategory: String, CaseIterable, Codable, Hashable, Sendable, Identifiable {
    case connectivity
    case passwordChange
    case notifications
    case updates
    case general

    public var id: String { rawValue }
}

public enum TroubleshootingTopicID: String, CaseIterable, Codable, Hashable, Sendable, Identifiable {
    // Connectivity
    case openDirectoryStuckOffline
    case vpnOrDomainUnreachable
    case machineNotBoundToDomain
    case credentialsExpiredOrAccountLocked
    case staleCacheOrInvalidData

    // Password change
    case passwordPolicyViolation
    case currentPasswordOrCredentialsInvalid
    case passwordChangeFailed
    case keychainSyncFailed

    // Notifications
    case notificationsPermissionDenied
    case backgroundHelperDisabled
    case notificationsSuppressedBySchedule

    // Updates
    case updateNetworkOrProxyError
    case updateVerificationFailed
    case updateInstallFailed

    // General
    case aiTranslationRequirements
    case exportLogsForSupport

    public var id: String { rawValue }

    public var category: TroubleshootingCategory {
        switch self {
        case .openDirectoryStuckOffline,
             .vpnOrDomainUnreachable,
             .machineNotBoundToDomain,
             .credentialsExpiredOrAccountLocked,
             .staleCacheOrInvalidData:
            return .connectivity
        case .passwordPolicyViolation,
             .currentPasswordOrCredentialsInvalid,
             .passwordChangeFailed,
             .keychainSyncFailed:
            return .passwordChange
        case .notificationsPermissionDenied,
             .backgroundHelperDisabled,
             .notificationsSuppressedBySchedule:
            return .notifications
        case .updateNetworkOrProxyError,
             .updateVerificationFailed,
             .updateInstallFailed:
            return .updates
        case .aiTranslationRequirements,
             .exportLogsForSupport:
            return .general
        }
    }

    public var routingPriority: Int {
        switch self {
        case .openDirectoryStuckOffline,
             .vpnOrDomainUnreachable,
             .machineNotBoundToDomain,
             .credentialsExpiredOrAccountLocked,
             .staleCacheOrInvalidData,
             .passwordPolicyViolation,
             .currentPasswordOrCredentialsInvalid,
             .passwordChangeFailed,
             .keychainSyncFailed:
            return 3
        case .backgroundHelperDisabled,
             .updateNetworkOrProxyError,
             .updateVerificationFailed,
             .updateInstallFailed:
            return 2
        case .notificationsPermissionDenied,
             .notificationsSuppressedBySchedule,
             .aiTranslationRequirements,
             .exportLogsForSupport:
            return 1
        }
    }
}

public struct DiagnosticFinding: Codable, Hashable, Sendable {
    public let topic: TroubleshootingTopicID
    public let detectedAt: Date
    public let technicalCode: String?

    public init(
        topic: TroubleshootingTopicID,
        detectedAt: Date = Date(),
        technicalCode: String? = nil
    ) {
        self.topic = topic
        self.detectedAt = detectedAt
        self.technicalCode = technicalCode
    }
}

public enum TroubleshootingDestination: Equatable, Hashable, Sendable {
    case topic(TroubleshootingTopicID)
    case generalFAQ
}

public struct DiagnosticAssessment: Equatable, Hashable, Sendable {
    public let findings: [DiagnosticFinding]

    public static let healthy = DiagnosticAssessment(findings: [])

    public init(findings: [DiagnosticFinding]) {
        self.findings = findings
    }

    public var hasIssues: Bool {
        !findings.isEmpty
    }

    public var uniqueTopics: [TroubleshootingTopicID] {
        var seen = Set<TroubleshootingTopicID>()
        var result: [TroubleshootingTopicID] = []
        for finding in findings {
            if seen.insert(finding.topic).inserted {
                result.append(finding.topic)
            }
        }
        return result
    }

    public var primaryTopic: TroubleshootingTopicID? {
        let topics = uniqueTopics
        guard !topics.isEmpty else { return nil }
        if topics.count == 1 {
            return topics[0]
        }
        guard let highestPriority = topics.map(\.routingPriority).max() else {
            return nil
        }
        let topPriorityTopics = topics.filter { $0.routingPriority == highestPriority }
        return topPriorityTopics.count == 1 ? topPriorityTopics[0] : nil
    }

    public var destination: TroubleshootingDestination? {
        let topics = uniqueTopics
        guard !topics.isEmpty else {
            return nil
        }
        if let primary = primaryTopic {
            return .topic(primary)
        }
        return .generalFAQ
    }

    public static func merging(_ assessments: [DiagnosticAssessment]) -> DiagnosticAssessment {
        var seen = Set<TroubleshootingTopicID>()
        var merged: [DiagnosticFinding] = []
        for assessment in assessments {
            for finding in assessment.findings {
                if seen.insert(finding.topic).inserted {
                    merged.append(finding)
                }
            }
        }
        return DiagnosticAssessment(findings: merged)
    }
}

extension PasswordInfo: @unchecked Sendable {}

public struct ADPasswordCheckResult: Sendable {
    public let info: PasswordInfo
    public let assessment: DiagnosticAssessment

    public init(info: PasswordInfo, assessment: DiagnosticAssessment) {
        self.info = info
        self.assessment = assessment
    }
}

public enum TroubleshootingClassifier {
    public static func topic(for error: PasswordChangeError) -> TroubleshootingTopicID {
        switch error {
        case .passwordPolicyFailed,
             .passwordTooShort,
             .passwordTooLong,
             .passwordNeedsLetter,
             .passwordNeedsDigit,
             .passwordChangeTooSoon:
            return .passwordPolicyViolation
        case .currentPasswordInvalid,
             .accountLocked,
             .notAuthorized:
            return .currentPasswordOrCredentialsInvalid
        case .activeDirectoryRequired:
            return .machineNotBoundToDomain
        case .domainUnavailable:
            return .vpnOrDomainUnreachable
        case .accountNotFound,
             .methodNotSupported,
             .operationFailed,
             .unknown:
            return .passwordChangeFailed
        }
    }

    public static func topic(for error: KeychainPasswordSyncError) -> TroubleshootingTopicID {
        _ = error
        return .keychainSyncFailed
    }

    public static func topic(for error: PMUpdateError) -> TroubleshootingTopicID {
        switch error {
        case .invalidGitHubResponse,
             .remoteVersionUnavailable,
             .missingExpectedAsset,
             .cancelled:
            return .updateNetworkOrProxyError
        case .invalidManifestSignature,
             .unknownManifestKeyID,
             .invalidManifestVersion,
             .manifestBundleMismatch,
             .checksumMismatch,
             .invalidArchiveEntry,
             .archiveContainsSymlink,
             .archiveMissingAppBundle,
             .bundleIdentifierMismatch,
             .bundleVersionMismatch,
             .bundleSignatureInvalid:
            return .updateVerificationFailed
        case .insecureBundlePermissions,
             .installationFailed,
             .processFailed,
             .invalidVersion,
             .remoteVersionNotNewer:
            return .updateInstallFailed
        }
    }

    public static func destination(forBackgroundUpdateErrorMessage message: String?) -> TroubleshootingDestination {
        guard let trimmed = message?.trimmingCharacters(in: .whitespacesAndNewlines).lowercased(), !trimmed.isEmpty else {
            return .generalFAQ
        }

        let verificationKeywords = [
            "signature",
            "checksum",
            "manifest",
            "symlink",
            "bundle identifier",
            "verification"
        ]
        for keyword in verificationKeywords {
            if trimmed.contains(keyword) {
                return .topic(.updateVerificationFailed)
            }
        }

        let installKeywords = [
            "permission",
            "install",
            "applications",
            "process failed"
        ]
        for keyword in installKeywords {
            if trimmed.contains(keyword) {
                return .topic(.updateInstallFailed)
            }
        }

        let networkKeywords = [
            "network",
            "offline",
            "internet",
            "timed out",
            "github",
            "proxy",
            "host",
            "dns",
            "connection",
            "ssl",
            "tls",
            "response"
        ]
        for keyword in networkKeywords {
            if trimmed.contains(keyword) {
                return .topic(.updateNetworkOrProxyError)
            }
        }

        return .generalFAQ
    }

    public static func parseOpenDirectoryADNodesOffline(from odutilOutput: String) -> Bool {
        var foundADSubnode = false
        var anyOnline = false

        for rawLine in odutilOutput.split(whereSeparator: \.isNewline) {
            let trimmed = rawLine.trimmingCharacters(in: .whitespacesAndNewlines)
            guard trimmed.hasPrefix("/Active Directory/") else { continue }

            foundADSubnode = true
            let tokens = trimmed.components(separatedBy: .whitespaces).filter { !$0.isEmpty }
            if tokens.contains(where: { $0.caseInsensitiveCompare("Online") == .orderedSame }) {
                anyOnline = true
            }
        }

        return foundADSubnode && !anyOnline
    }

    public static func parseLDAPSRVHosts(from hostOutput: String) -> [(host: String, port: UInt16)] {
        struct SRVRecord {
            let priority: UInt16
            let weight: UInt16
            let port: UInt16
            let host: String
        }

        var parsed: [SRVRecord] = []

        for rawLine in hostOutput.split(whereSeparator: \.isNewline) {
            let trimmed = rawLine.trimmingCharacters(in: .whitespacesAndNewlines)
            guard trimmed.contains("has SRV record") else { continue }

            let tokens = trimmed.components(separatedBy: .whitespaces).filter { !$0.isEmpty }
            guard let recordIndex = tokens.firstIndex(of: "record"),
                  recordIndex + 4 < tokens.count else {
                continue
            }

            let priorityToken = tokens[recordIndex + 1]
            let weightToken = tokens[recordIndex + 2]
            let portToken = tokens[recordIndex + 3]
            var hostToken = tokens[recordIndex + 4]

            guard let priority = UInt16(priorityToken),
                  let weight = UInt16(weightToken),
                  let port = UInt16(portToken) else {
                continue
            }
            if hostToken.hasSuffix(".") {
                hostToken.removeLast()
            }
            guard !hostToken.isEmpty else { continue }

            parsed.append(SRVRecord(priority: priority, weight: weight, port: port, host: hostToken))
        }

        parsed.sort { lhs, rhs in
            if lhs.priority != rhs.priority {
                return lhs.priority < rhs.priority
            }
            if lhs.weight != rhs.weight {
                return lhs.weight > rhs.weight
            }
            return lhs.host.localizedCaseInsensitiveCompare(rhs.host) == .orderedAscending
        }

        var results: [(host: String, port: UInt16)] = []
        var seen = Set<String>()
        for record in parsed {
            let key = "\(record.host.lowercased()):\(record.port)"
            if seen.insert(key).inserted {
                results.append((host: record.host, port: record.port))
            }
        }

        return results
    }

    public static func classifyADFailure(
        configuredDomain: String?,
        hadStaleLocalSearchTimestamp: Bool,
        hadCommandFailures: Bool,
        openDirectoryNodesOffline: Bool?,
        domainControllerReachable: Bool?,
        passwordExpired: Bool,
        now: Date = Date()
    ) -> DiagnosticAssessment {
        var findings: [DiagnosticFinding] = []
        let domain = configuredDomain?.trimmingCharacters(in: .whitespacesAndNewlines)

        if domain == nil || domain?.isEmpty == true {
            findings.append(DiagnosticFinding(topic: .machineNotBoundToDomain, detectedAt: now, technicalCode: "PM-AD-001"))
        } else if openDirectoryNodesOffline == true && domainControllerReachable == true {
            findings.append(DiagnosticFinding(topic: .openDirectoryStuckOffline, detectedAt: now, technicalCode: "PM-AD-002"))
        } else if domainControllerReachable == false {
            findings.append(DiagnosticFinding(topic: .vpnOrDomainUnreachable, detectedAt: now, technicalCode: "PM-AD-003"))
        } else if domainControllerReachable == nil && openDirectoryNodesOffline == true {
            findings.append(DiagnosticFinding(topic: .vpnOrDomainUnreachable, detectedAt: now, technicalCode: "PM-AD-003"))
        } else if hadStaleLocalSearchTimestamp && !hadCommandFailures {
            findings.append(DiagnosticFinding(topic: .staleCacheOrInvalidData, detectedAt: now, technicalCode: "PM-AD-004"))
        } else if domainControllerReachable == nil && hadCommandFailures {
            findings.append(DiagnosticFinding(topic: .vpnOrDomainUnreachable, detectedAt: now, technicalCode: "PM-AD-003"))
        } else {
            findings.append(DiagnosticFinding(topic: .staleCacheOrInvalidData, detectedAt: now, technicalCode: "PM-AD-004"))
        }

        if passwordExpired {
            findings.append(DiagnosticFinding(topic: .credentialsExpiredOrAccountLocked, detectedAt: now, technicalCode: "PM-AD-005"))
        }

        return DiagnosticAssessment(findings: findings)
    }
}
