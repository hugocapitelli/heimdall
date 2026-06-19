import Foundation
import HeimdallAutomationKit
import HeimdallFoundation

public enum HeimdallDaemonMode: String, Codable, Sendable {
    case auto
    case manual
    case mcp
}

public struct HeimdallBridgeDaemonStopRequest: Codable, Sendable {
    public let expectedPID: pid_t

    public init(expectedPID: pid_t) {
        self.expectedPID = expectedPID
    }
}

public struct HeimdallDaemonActivityStatus: Codable, Sendable {
    public let activeRequests: Int
    public let lastActivityAt: Date?
    public let idleTimeoutSeconds: Double?
    public let idleExitAt: Date?

    public init(
        activeRequests: Int,
        lastActivityAt: Date?,
        idleTimeoutSeconds: Double?,
        idleExitAt: Date?)
    {
        self.activeRequests = activeRequests
        self.lastActivityAt = lastActivityAt
        self.idleTimeoutSeconds = idleTimeoutSeconds
        self.idleExitAt = idleExitAt
    }
}

public struct HeimdallDaemonBridgeStatus: Codable, Sendable {
    public let socketPath: String
    public let hostKind: HeimdallBridgeHostKind
    /// Protocol-1.0-safe operation cases retained for legacy decoders.
    public let allowedOperations: [HeimdallBridgeOperation]
    /// Complete current capability set as raw names; unknown names are safe for older clients to ignore.
    public let availableOperationNames: [String]?

    public init(
        socketPath: String,
        hostKind: HeimdallBridgeHostKind,
        allowedOperations: [HeimdallBridgeOperation],
        availableOperationNames: [String]? = nil)
    {
        self.socketPath = socketPath
        self.hostKind = hostKind
        self.allowedOperations = allowedOperations
        self.availableOperationNames = availableOperationNames
    }
}

public struct HeimdallDaemonSnapshotStatus: Codable, Sendable {
    public let backend: String
    public let snapshotCount: Int
    public let lastAccessedAt: Date?
    public let storagePath: String

    public init(
        backend: String,
        snapshotCount: Int,
        lastAccessedAt: Date?,
        storagePath: String)
    {
        self.backend = backend
        self.snapshotCount = snapshotCount
        self.lastAccessedAt = lastAccessedAt
        self.storagePath = storagePath
    }
}

public struct HeimdallDaemonWindowTrackerStatus: Codable, Sendable {
    public let trackedWindows: Int
    public let lastEventAt: Date?
    public let lastPollAt: Date?
    public let axObserverCount: Int
    public let cgPollIntervalMs: Int

    public init(
        trackedWindows: Int,
        lastEventAt: Date?,
        lastPollAt: Date?,
        axObserverCount: Int,
        cgPollIntervalMs: Int)
    {
        self.trackedWindows = trackedWindows
        self.lastEventAt = lastEventAt
        self.lastPollAt = lastPollAt
        self.axObserverCount = axObserverCount
        self.cgPollIntervalMs = cgPollIntervalMs
    }
}

public struct HeimdallDaemonStatus: Codable, Sendable {
    public let running: Bool
    public let pid: pid_t?
    public let startedAt: Date?
    public let mode: HeimdallDaemonMode?
    public let bridge: HeimdallDaemonBridgeStatus?
    public let permissions: PermissionsStatus?
    public let snapshots: HeimdallDaemonSnapshotStatus?
    public let windowTracker: HeimdallDaemonWindowTrackerStatus?
    public let browser: HeimdallBridgeBrowserStatus?
    public let activity: HeimdallDaemonActivityStatus?
    public let supportsConditionalStop: Bool?

    public init(
        running: Bool,
        pid: pid_t? = nil,
        startedAt: Date? = nil,
        mode: HeimdallDaemonMode? = nil,
        bridge: HeimdallDaemonBridgeStatus? = nil,
        permissions: PermissionsStatus? = nil,
        snapshots: HeimdallDaemonSnapshotStatus? = nil,
        windowTracker: HeimdallDaemonWindowTrackerStatus? = nil,
        browser: HeimdallBridgeBrowserStatus? = nil,
        activity: HeimdallDaemonActivityStatus? = nil,
        supportsConditionalStop: Bool? = nil)
    {
        self.running = running
        self.pid = pid
        self.startedAt = startedAt
        self.mode = mode
        self.bridge = bridge
        self.permissions = permissions
        self.snapshots = snapshots
        self.windowTracker = windowTracker
        self.browser = browser
        self.activity = activity
        self.supportsConditionalStop = supportsConditionalStop
    }
}

@MainActor
public protocol HeimdallDaemonControlProviding: AnyObject, Sendable {
    func daemonStatus() async -> HeimdallDaemonStatus
    func requestStop() async -> Bool
    func recordActivityStart(operation: HeimdallBridgeOperation) async
    func recordActivityEnd(operation: HeimdallBridgeOperation) async
}

@MainActor
extension HeimdallDaemonControlProviding {
    public func recordActivityStart(operation _: HeimdallBridgeOperation) async {}
    public func recordActivityEnd(operation _: HeimdallBridgeOperation) async {}
}

@MainActor
public protocol HeimdallConditionalDaemonControlProviding: HeimdallDaemonControlProviding {
    func requestStop(expectedPID: pid_t) async -> Bool
    func admitActivity(operation: HeimdallBridgeOperation) async -> Bool
}
