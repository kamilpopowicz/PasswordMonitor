import Foundation
import Darwin

/// Reads the current Active Directory domain from macOS system configuration.
public struct SystemADDomainResolver {
    private static let dsconfigadPath = "/usr/sbin/dsconfigad"
    private static let dsclPath = "/usr/bin/dscl"
    private static let cacheTTL: TimeInterval = 60
    private static let nodeListCacheTTL: TimeInterval = 60

    private static var cachedDomain: (domain: String, expires: Date)?
    private static var cachedNodeList: (nodes: [String], expires: Date)?

    /// Returns the domain the machine is bound to, if any. The value is cached briefly to avoid repeating the system command.
    public static func currentDomain() -> String? {
        if let cached = cachedDomain, cached.expires > Date() {
            return cached.domain
        }

        guard let fetched = fetchDomainFromSystem() else {
            cachedDomain = nil
            return nil
        }

        cachedDomain = (domain: fetched, expires: Date().addingTimeInterval(cacheTTL))
        return fetched
    }

    /// Finds the DSCL node name that matches the configured domain (FQDN or short label).
    /// Falls back to `configuredDomain` if no node can be resolved.
    public static func adNodeName(for configuredDomain: String) -> String? {
        guard FileManager.default.isExecutableFile(atPath: dsclPath) else {
            return nil
        }

        guard let nodes = listActiveDirectoryNodes(), !nodes.isEmpty else {
            return nil
        }

        return matchingNode(for: configuredDomain, nodes: nodes)
    }

    static func matchingNode(for domain: String, nodes: [String]) -> String? {
        let trimmedDomain = domain.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedDomain.isEmpty else {
            return nil
        }

        let components = trimmedDomain.split(separator: ".")
        var candidates = Set<String>()
        candidates.insert(trimmedDomain)
        candidates.insert(trimmedDomain.lowercased())
        candidates.insert(trimmedDomain.uppercased())

        if let first = components.first {
            let base = String(first)
            candidates.insert(base)
            candidates.insert(base.lowercased())
            candidates.insert(base.uppercased())
        }

        if components.count > 1 {
            let withoutSuffix = components.dropLast().joined(separator: ".")
            candidates.insert(withoutSuffix)
            candidates.insert(withoutSuffix.lowercased())
            candidates.insert(withoutSuffix.uppercased())
        }

        for node in nodes {
            let normalizedNode = node.trimmingCharacters(in: .whitespacesAndNewlines)
            for candidate in candidates {
                if normalizedNode.caseInsensitiveCompare(candidate) == .orderedSame {
                    return node
                }
            }
        }

        return nil
    }

    private static func listActiveDirectoryNodes() -> [String]? {
        if let cached = cachedNodeList, cached.expires > Date() {
            return cached.nodes
        }

        guard FileManager.default.isExecutableFile(atPath: dsclPath) else {
            return nil
        }

        let task = Process()
        task.executableURL = URL(fileURLWithPath: dsclPath)
        task.arguments = ["/Active Directory", "-list", "/"]

        let outputPipe = Pipe()
        let errorPipe = Pipe()
        task.standardOutput = outputPipe
        task.standardError = errorPipe

        do {
            try task.run()
            task.waitUntilExit()
        } catch {
            return nil
        }

        guard task.terminationStatus == 0 else {
            _ = errorPipe.fileHandleForReading.readDataToEndOfFile()
            Logger.shared.log("AD node list command failed (exitCode=\(task.terminationStatus))", level: .warning)
            return nil
        }

        let data = outputPipe.fileHandleForReading.readDataToEndOfFile()
        guard let output = String(data: data, encoding: .utf8) else {
            return nil
        }

        let nodes = parseNodes(from: output)
        cachedNodeList = (nodes: nodes, expires: Date().addingTimeInterval(nodeListCacheTTL))

        let masked = nodes
            .map { maskNodeName($0) }
            .joined(separator: ", ")
        Logger.shared.logLocalized("log_ad_nodes_detected %@", masked.isEmpty ? "<none>" : masked)

        return nodes
    }

    private static func maskNodeName(_ value: String) -> String {
        let trimmed = value.trimmingCharacters(in: .whitespacesAndNewlines)
        guard trimmed.count >= 3 else { return String(repeating: "*", count: max(1, trimmed.count)) }
        let first = trimmed.prefix(1)
        let last = trimmed.suffix(2)
        let maskCount = max(0, trimmed.count - 3)
        return "\(first)\(String(repeating: "*", count: maskCount))\(last)"
    }

    private static func parseNodes(from output: String) -> [String] {
        return output
            .split(whereSeparator: { $0.isNewline })
            .map { String($0).trimmingCharacters(in: .whitespacesAndNewlines) }
            .filter { !$0.isEmpty }
    }

    private static func fetchDomainFromSystem() -> String? {
        guard FileManager.default.isExecutableFile(atPath: dsconfigadPath) else { return nil }

        let task = Process()
        task.executableURL = URL(fileURLWithPath: dsconfigadPath)
        task.arguments = ["-show"]

        let pipe = Pipe()
        task.standardOutput = pipe

        do {
            try task.run()
            task.waitUntilExit()
        } catch {
            return nil
        }

        guard task.terminationStatus == 0 else {
            return nil
        }

        let data = pipe.fileHandleForReading.readDataToEndOfFile()
        guard let output = String(data: data, encoding: .utf8) else { return nil }

        return parseDomain(from: output)
    }

    private static let odutilPath = "/usr/bin/odutil"
    private static let hostPath = "/usr/bin/host"

    private final class LockedBox<Value>: @unchecked Sendable {
        private let lock = NSLock()
        private var storage: Value

        init(_ value: Value) {
            self.storage = value
        }

        var value: Value {
            get {
                lock.lock()
                defer { lock.unlock() }
                return storage
            }
            set {
                lock.lock()
                defer { lock.unlock() }
                storage = newValue
            }
        }
    }

    private enum TCPCheckOutcome {
        case connected
        case unreachable
        case timedOut
    }

    private struct ResolvedSocketAddress: @unchecked Sendable {
        let family: Int32
        let socktype: Int32
        let `protocol`: Int32
        let length: socklen_t
        let storage: sockaddr_storage
    }

    /// Runs OpenDirectory node state and Domain Controller reachability probes in parallel
    /// under a single shared wall-clock budget.
    public static func probeFailureDiagnostics(
        for domain: String,
        totalTimeout: TimeInterval = 3.0
    ) -> (openDirectoryNodesOffline: Bool?, domainControllerReachable: Bool?) {
        let deadline = Date().addingTimeInterval(max(0.2, totalTimeout))
        let group = DispatchGroup()
        let odBox = LockedBox<Bool?>(nil)
        let dcBox = LockedBox<Bool?>(nil)

        group.enter()
        DispatchQueue.global(qos: .userInitiated).async {
            odBox.value = areActiveDirectoryNodesOffline(deadline: deadline)
            group.leave()
        }

        group.enter()
        DispatchQueue.global(qos: .userInitiated).async {
            dcBox.value = isDomainControllerReachable(for: domain, deadline: deadline)
            group.leave()
        }

        let remaining = max(0.05, deadline.timeIntervalSinceNow + 0.1)
        _ = group.wait(timeout: .now() + remaining)
        return (odBox.value, dcBox.value)
    }

    /// Checks whether Active Directory nodes in Open Directory are currently offline.
    public static func areActiveDirectoryNodesOffline(timeout: TimeInterval = 1.5) -> Bool? {
        areActiveDirectoryNodesOffline(deadline: Date().addingTimeInterval(max(0.1, timeout)))
    }

    private static func areActiveDirectoryNodesOffline(deadline: Date) -> Bool? {
        let remaining = deadline.timeIntervalSinceNow
        guard remaining > 0 else { return nil }

        guard let result = runProcessWithTimeout(
            executablePath: odutilPath,
            arguments: ["show", "nodenames"],
            timeout: remaining
        ) else {
            return nil
        }

        guard result.exitCode == 0 else {
            return nil
        }

        return TroubleshootingClassifier.parseOpenDirectoryADNodesOffline(from: result.output)
    }

    /// Checks whether any Domain Controller for the specified domain is reachable via LDAP SRV records.
    /// Returns `nil` when the probe times out or cannot run (indeterminate), `false` only on confirmed DNS/TCP failure.
    public static func isDomainControllerReachable(for domain: String, timeout: TimeInterval = 2.5) -> Bool? {
        isDomainControllerReachable(for: domain, deadline: Date().addingTimeInterval(max(0.2, timeout)))
    }

    private static func isDomainControllerReachable(for domain: String, deadline: Date) -> Bool? {
        let trimmedDomain = domain.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmedDomain.isEmpty else {
            return nil
        }

        guard FileManager.default.isExecutableFile(atPath: hostPath) else {
            return nil
        }

        let hostBudget = min(1.5, deadline.timeIntervalSinceNow)
        guard hostBudget > 0 else {
            return nil
        }

        guard let result = runProcessWithTimeout(
            executablePath: hostPath,
            arguments: ["-t", "SRV", "_ldap._tcp.\(trimmedDomain)"],
            timeout: hostBudget
        ) else {
            return nil
        }

        guard result.exitCode == 0 else {
            return false
        }

        let srvHosts = TroubleshootingClassifier.parseLDAPSRVHosts(from: result.output)
        guard !srvHosts.isEmpty else {
            return false
        }

        let candidates = Array(srvHosts.prefix(3))
        var anyTimedOut = false
        var anyDefinitiveFailure = false

        for candidate in candidates {
            let remaining = deadline.timeIntervalSinceNow
            if remaining <= 0 {
                anyTimedOut = true
                break
            }

            let perCandidateDeadline = Date().addingTimeInterval(min(remaining, 0.9))
            switch checkTCPConnectivity(host: candidate.host, port: candidate.port, deadline: perCandidateDeadline) {
            case .connected:
                return true
            case .unreachable:
                anyDefinitiveFailure = true
            case .timedOut:
                anyTimedOut = true
            }
        }

        if anyTimedOut && !anyDefinitiveFailure {
            return nil
        }
        return anyDefinitiveFailure ? false : nil
    }

    private static func runProcessWithTimeout(
        executablePath: String,
        arguments: [String],
        timeout: TimeInterval
    ) -> (exitCode: Int32, output: String)? {
        guard timeout > 0, FileManager.default.isExecutableFile(atPath: executablePath) else {
            return nil
        }

        let process = Process()
        process.executableURL = URL(fileURLWithPath: executablePath)
        process.arguments = arguments

        let pipe = Pipe()
        process.standardOutput = pipe
        process.standardError = FileHandle.nullDevice

        do {
            try process.run()
        } catch {
            return nil
        }

        let semaphore = DispatchSemaphore(value: 0)
        let outputBox = LockedBox<Data>(Data())

        DispatchQueue.global(qos: .userInitiated).async {
            let data = pipe.fileHandleForReading.readDataToEndOfFile()
            process.waitUntilExit()
            outputBox.value = data
            semaphore.signal()
        }

        let waitResult = semaphore.wait(timeout: .now() + timeout)
        if waitResult == .timedOut {
            if process.isRunning {
                let pid = process.processIdentifier
                process.terminate()
                if semaphore.wait(timeout: .now() + 0.1) == .timedOut, process.isRunning, pid > 0 {
                    _ = kill(pid, SIGKILL)
                }
            }
            return nil
        }

        let output = String(data: outputBox.value, encoding: .utf8) ?? ""
        return (process.terminationStatus, output)
    }

    private static func resolveAddresses(
        host: String,
        port: UInt16,
        deadline: Date
    ) -> [ResolvedSocketAddress]? {
        let remaining = deadline.timeIntervalSinceNow
        guard remaining > 0 else { return nil }

        let semaphore = DispatchSemaphore(value: 0)
        let resultBox = LockedBox<[ResolvedSocketAddress]?>(nil)

        DispatchQueue.global(qos: .userInitiated).async {
            var hints = addrinfo()
            hints.ai_family = AF_UNSPEC
            hints.ai_socktype = SOCK_STREAM
            hints.ai_protocol = IPPROTO_TCP

            var res: UnsafeMutablePointer<addrinfo>?
            let status = getaddrinfo(host, String(port), &hints, &res)
            guard status == 0, let firstAddr = res else {
                resultBox.value = []
                semaphore.signal()
                return
            }
            defer { freeaddrinfo(res) }

            var resolved: [ResolvedSocketAddress] = []
            var current: UnsafeMutablePointer<addrinfo>? = firstAddr
            while let addr = current {
                if let sa = addr.pointee.ai_addr,
                   Int(addr.pointee.ai_addrlen) <= MemoryLayout<sockaddr_storage>.size {
                    var storage = sockaddr_storage()
                    memcpy(&storage, sa, Int(addr.pointee.ai_addrlen))
                    resolved.append(
                        ResolvedSocketAddress(
                            family: addr.pointee.ai_family,
                            socktype: addr.pointee.ai_socktype,
                            protocol: addr.pointee.ai_protocol,
                            length: addr.pointee.ai_addrlen,
                            storage: storage
                        )
                    )
                }
                current = addr.pointee.ai_next
            }
            resultBox.value = resolved
            semaphore.signal()
        }

        if semaphore.wait(timeout: .now() + remaining) == .timedOut {
            return nil
        }
        return resultBox.value
    }

    private static func checkTCPConnectivity(
        host: String,
        port: UInt16,
        deadline: Date
    ) -> TCPCheckOutcome {
        guard let addresses = resolveAddresses(host: host, port: port, deadline: deadline) else {
            return .timedOut
        }
        guard !addresses.isEmpty else {
            return .unreachable
        }

        var anyTimedOut = false
        var anyRejected = false

        for address in addresses {
            let remaining = deadline.timeIntervalSinceNow
            if remaining <= 0 {
                anyTimedOut = true
                break
            }

            let sock = socket(address.family, address.socktype, address.protocol)
            guard sock >= 0 else {
                anyRejected = true
                continue
            }
            defer { close(sock) }

            let flags = fcntl(sock, F_GETFL, 0)
            _ = fcntl(sock, F_SETFL, flags | O_NONBLOCK)

            var storage = address.storage
            let connectResult: Int32 = withUnsafePointer(to: &storage) { ptr in
                ptr.withMemoryRebound(to: sockaddr.self, capacity: 1) { saPtr in
                    connect(sock, saPtr, address.length)
                }
            }

            if connectResult == 0 {
                return .connected
            }

            if errno == EINPROGRESS {
                var pfd = pollfd(fd: sock, events: Int16(POLLOUT), revents: 0)
                while true {
                    let pollRemaining = deadline.timeIntervalSinceNow
                    if pollRemaining <= 0 {
                        anyTimedOut = true
                        break
                    }
                    let timeoutMs = Int32(max(1, Int(pollRemaining * 1000)))
                    let pollResult = poll(&pfd, 1, timeoutMs)
                    if pollResult < 0 && errno == EINTR {
                        continue
                    }
                    if pollResult > 0 {
                        var sockErr: Int32 = 0
                        var sockErrLen = socklen_t(MemoryLayout<Int32>.size)
                        if getsockopt(sock, SOL_SOCKET, SO_ERROR, &sockErr, &sockErrLen) == 0 && sockErr == 0 {
                            return .connected
                        }
                        anyRejected = true
                    } else if pollResult == 0 {
                        anyTimedOut = true
                    } else {
                        anyRejected = true
                    }
                    break
                }
            } else {
                anyRejected = true
            }
        }

        if anyRejected {
            return .unreachable
        }
        return anyTimedOut ? .timedOut : .unreachable
    }

    static func parseDomain(from output: String) -> String? {
        for line in output.split(whereSeparator: { $0.isNewline }) {
            let components = line.split(separator: "=", maxSplits: 1)
            guard components.count == 2 else { continue }
            let key = components[0].trimmingCharacters(in: .whitespacesAndNewlines)
            if key.caseInsensitiveCompare("Active Directory Domain") == .orderedSame {
                let value = components[1].trimmingCharacters(in: .whitespacesAndNewlines)
                guard !value.isEmpty else { continue }
                return value
            }
        }
        return nil
    }
}
