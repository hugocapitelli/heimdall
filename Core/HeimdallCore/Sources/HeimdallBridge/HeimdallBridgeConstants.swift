import Foundation

public enum HeimdallBridgeConstants {
    public static let socketName = "bridge.sock"

    /// Socket hosted by Heimdall.app (primary host).
    public static var heimdallSocketPath: String {
        self.applicationSupportSocketPath(appDirectoryName: "Heimdall", socketName: self.socketName)
    }

    /// Socket hosted by the reusable on-demand or manually started daemon.
    public static var daemonSocketPath: String {
        self.applicationSupportSocketPath(appDirectoryName: "Heimdall", socketName: "daemon.sock")
    }

    /// Socket hosted by Claude.app (fallback host; piggyback on Claude Desktop TCC grants).
    public static var claudeSocketPath: String {
        self.applicationSupportSocketPath(appDirectoryName: "Claude", socketName: self.socketName)
    }

    /// Socket hosted by Clawdbot.app (fallback host).
    public static var clawdbotSocketPath: String {
        self.applicationSupportSocketPath(appDirectoryName: "clawdbot", socketName: self.socketName)
    }

    /// Current protocol version supported by this build.
    public static let protocolVersion = HeimdallBridgeProtocolVersion(major: 1, minor: 9)

    /// Oldest protocol version this build can serve without changing request semantics.
    public static let minimumProtocolVersion = HeimdallBridgeProtocolVersion(major: 1, minor: 0)

    /// Compatible protocol range for negotiation. Update when introducing breaking changes.
    public static let supportedProtocolRange: ClosedRange<HeimdallBridgeProtocolVersion> =
        minimumProtocolVersion...protocolVersion

    /// Default deadline for one Bridge request or response.
    public static let defaultRequestTimeoutSeconds: TimeInterval = 10

    /// Build identifier advertised during handshake (falls back to "dev").
    public static var buildIdentifier: String {
        let info = Bundle.main.infoDictionary
        let version = info?["CFBundleVersion"] as? String
        let short = info?["CFBundleShortVersionString"] as? String
        switch (short, version) {
        case let (short?, version?):
            return "\(short) (\(version))"
        case let (nil, version?):
            return version
        default:
            return "dev"
        }
    }

    private static func applicationSupportSocketPath(appDirectoryName: String, socketName: String) -> String {
        let fileManager = FileManager.default
        let baseDirectory = fileManager.urls(for: .applicationSupportDirectory, in: .userDomainMask).first
            ?? fileManager.homeDirectoryForCurrentUser.appendingPathComponent("Library/Application Support")
        let directory = baseDirectory.appendingPathComponent(appDirectoryName, isDirectory: true)
        return directory.appendingPathComponent(socketName, isDirectory: false).path
    }
}

extension JSONEncoder {
    public static func heimdallBridgeEncoder() -> JSONEncoder {
        let encoder = JSONEncoder()
        // Keep legacy 1.0–1.8 date fields wire-compatible. Ordering-sensitive 1.9 fields use
        // model-specific numeric reference-date encoding so they retain subsecond precision.
        encoder.dateEncodingStrategy = .iso8601
        return encoder
    }
}

extension JSONDecoder {
    public static func heimdallBridgeDecoder() -> JSONDecoder {
        let decoder = JSONDecoder()
        decoder.dateDecodingStrategy = .custom { decoder in
            let container = try decoder.singleValueContainer()
            let value = try container.decode(String.self)
            guard let date = HeimdallBridgeDateCoding.date(from: value) else {
                throw DecodingError.dataCorruptedError(
                    in: container,
                    debugDescription: "Invalid Heimdall Bridge ISO-8601 date: \(value)")
            }
            return date
        }
        return decoder
    }
}

private enum HeimdallBridgeDateCoding {
    static func date(from value: String) -> Date? {
        let formatter = ISO8601DateFormatter()
        formatter.formatOptions = [.withInternetDateTime]

        guard let decimalIndex = value.firstIndex(of: ".") else {
            return formatter.date(from: value)
        }
        let fractionalStart = value.index(after: decimalIndex)
        let fractionalEnd = value[fractionalStart...].firstIndex(where: { !$0.isNumber }) ?? value.endIndex
        let fractionalDigits = value[fractionalStart..<fractionalEnd]
        guard !fractionalDigits.isEmpty,
              let fraction = Double("0.\(fractionalDigits)")
        else {
            return nil
        }

        let wholeSecondsValue = String(value[..<decimalIndex] + value[fractionalEnd...])
        guard let wholeSeconds = formatter.date(from: wholeSecondsValue) else {
            return nil
        }
        return wholeSeconds.addingTimeInterval(fraction)
    }
}
