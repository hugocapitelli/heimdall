import Darwin
import Foundation
import HeimdallAutomationKit

public struct HeimdallBridgeProtocolVersion: Codable, Sendable, Comparable, Hashable {
    public let major: Int
    public let minor: Int

    public init(major: Int, minor: Int) {
        self.major = major
        self.minor = minor
    }

    public static func < (lhs: HeimdallBridgeProtocolVersion, rhs: HeimdallBridgeProtocolVersion) -> Bool {
        if lhs.major != rhs.major { return lhs.major < rhs.major }
        return lhs.minor < rhs.minor
    }
}

public enum HeimdallBridgeHostKind: String, Codable, Sendable, CaseIterable {
    case gui
    case helper
    case onDemand
    case inProcess
}

public enum HeimdallBridgePermissionKind: String, Codable, Sendable {
    case screenRecording
    case accessibility
    case postEvent
    case appleScript
}

public enum HeimdallBridgeOperation: String, Codable, Sendable, CaseIterable, Hashable {
    // Core
    case permissionsStatus
    case requestPostEventPermission
    case daemonStatus
    case daemonStop
    // Browser MCP
    case browserStatus
    case browserConnect
    case browserDisconnect
    case browserExecute
    // Capture
    case captureScreen
    case captureWindow
    case captureFrontmost
    case captureArea
    case detectElements
    case inspectAccessibilityTree
    case desktopObservation
    // Input & automation
    case click
    case type
    case typeActions
    case targetedTypeActions
    case setValue
    case performAction
    case scroll
    case hotkey
    case targetedHotkey
    case targetedClick
    case exactWindowTargetedClick
    case swipe
    case drag
    case moveMouse
    case waitForElement
    // Windows
    case listWindows
    case focusWindow
    case moveWindow
    case resizeWindow
    case setWindowBounds
    case closeWindow
    case minimizeWindow
    case maximizeWindow
    case getFocusedWindow
    // Applications
    case listApplications
    case findApplication
    case getFrontmostApplication
    case isApplicationRunning
    case launchApplication
    case launchApplicationWithOptions
    case relaunchApplicationWithOptions
    case activateApplication
    case quitApplication
    case hideApplication
    case unhideApplication
    case hideOtherApplications
    case showAllApplications
    // Menus
    case listMenus
    case listFrontmostMenus
    case clickMenuItem
    case clickMenuItemByName
    // Menu bar extras
    case listMenuExtras
    case clickMenuExtra
    case menuExtraOpenMenuFrame
    case listMenuBarItems
    case clickMenuBarItemNamed
    case clickMenuBarItemIndex
    // Dock
    case listDockItems
    case launchDockItem
    case rightClickDockItem
    case hideDock
    case showDock
    case isDockHidden
    case findDockItem
    // Dialogs
    case dialogFindActive
    case dialogClickButton
    case dialogEnterText
    case dialogHandleFile
    case dialogDismiss
    case dialogListElements
    // Snapshots/cache
    case createSnapshot
    case storeDetectionResult
    case getDetectionResult
    case storeScreenshot
    case storeAnnotatedScreenshot
    case listSnapshots
    case getMostRecentSnapshot
    case invalidateImplicitLatestSnapshot
    case cleanSnapshot
    case cleanSnapshotsOlderThan
    case cleanAllSnapshots
    case _appleScriptProbe

    /// Filters operations to cases a peer at `version` can decode.
    public static func compatible(
        _ operations: Set<Self>,
        with version: HeimdallBridgeProtocolVersion) -> Set<Self>
    {
        var compatible = operations
        if version < HeimdallBridgeProtocolVersion(major: 1, minor: 1) {
            compatible.remove(.targetedHotkey)
        }
        if version < HeimdallBridgeProtocolVersion(major: 1, minor: 2) {
            compatible.remove(.requestPostEventPermission)
        }
        if version < HeimdallBridgeProtocolVersion(major: 1, minor: 3) {
            compatible.remove(.setValue)
            compatible.remove(.performAction)
        }
        if version < HeimdallBridgeProtocolVersion(major: 1, minor: 4) {
            compatible.remove(.browserStatus)
            compatible.remove(.browserConnect)
            compatible.remove(.browserDisconnect)
            compatible.remove(.browserExecute)
        }
        if version < HeimdallBridgeProtocolVersion(major: 1, minor: 5) {
            compatible.remove(.desktopObservation)
        }
        if version < HeimdallBridgeProtocolVersion(major: 1, minor: 6) {
            compatible.remove(.targetedClick)
        }
        if version < HeimdallBridgeProtocolVersion(major: 1, minor: 7) {
            compatible.remove(.inspectAccessibilityTree)
        }
        if version < HeimdallBridgeProtocolVersion(major: 1, minor: 8) {
            compatible.remove(.targetedTypeActions)
        }
        if version < HeimdallBridgeProtocolVersion(major: 1, minor: 9) {
            compatible.remove(.launchApplicationWithOptions)
            compatible.remove(.relaunchApplicationWithOptions)
            compatible.remove(.invalidateImplicitLatestSnapshot)
            compatible.remove(.exactWindowTargetedClick)
        }
        return compatible
    }
}

public struct HeimdallBridgeClientIdentity: Codable, Sendable {
    public let bundleIdentifier: String?
    public let teamIdentifier: String?
    public let processIdentifier: pid_t
    public let hostname: String?

    public init(
        bundleIdentifier: String?,
        teamIdentifier: String?,
        processIdentifier: pid_t,
        hostname: String? = nil)
    {
        self.bundleIdentifier = bundleIdentifier
        self.teamIdentifier = teamIdentifier
        self.processIdentifier = processIdentifier
        self.hostname = hostname
    }
}

public struct HeimdallBridgeHandshake: Codable, Sendable {
    public let protocolVersion: HeimdallBridgeProtocolVersion
    public let client: HeimdallBridgeClientIdentity
    public let requestedHostKind: HeimdallBridgeHostKind?

    public init(
        protocolVersion: HeimdallBridgeProtocolVersion,
        client: HeimdallBridgeClientIdentity,
        requestedHostKind: HeimdallBridgeHostKind? = nil)
    {
        self.protocolVersion = protocolVersion
        self.client = client
        self.requestedHostKind = requestedHostKind
    }
}

public struct HeimdallBridgeHandshakeResponse: Codable, Sendable {
    public let negotiatedVersion: HeimdallBridgeProtocolVersion
    public let hostKind: HeimdallBridgeHostKind
    public let build: String?
    public let supportedOperations: [HeimdallBridgeOperation]
    /// Current permission status of the host process (TCC grants).
    public let permissions: PermissionsStatus?
    /// Operations that are currently enabled given the host's permission status.
    public let enabledOperations: [HeimdallBridgeOperation]?
    /// Map of operation rawValue to the permissions it requires so clients can surface missing grants.
    public let permissionTags: [String: [HeimdallBridgePermissionKind]]

    public init(
        negotiatedVersion: HeimdallBridgeProtocolVersion,
        hostKind: HeimdallBridgeHostKind,
        build: String?,
        supportedOperations: [HeimdallBridgeOperation],
        permissions: PermissionsStatus? = nil,
        enabledOperations: [HeimdallBridgeOperation]? = nil,
        permissionTags: [String: [HeimdallBridgePermissionKind]] = [:])
    {
        self.negotiatedVersion = negotiatedVersion
        self.hostKind = hostKind
        self.build = build
        self.supportedOperations = supportedOperations
        self.permissions = permissions
        self.enabledOperations = enabledOperations
        self.permissionTags = permissionTags
    }

    private enum CodingKeys: String, CodingKey {
        case negotiatedVersion
        case hostKind
        case build
        case supportedOperations
        case permissions
        case enabledOperations
        case permissionTags
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.negotiatedVersion = try container.decode(HeimdallBridgeProtocolVersion.self, forKey: .negotiatedVersion)
        self.hostKind = try container.decode(HeimdallBridgeHostKind.self, forKey: .hostKind)
        self.build = try container.decodeIfPresent(String.self, forKey: .build)
        self.supportedOperations = try container.decode([HeimdallBridgeOperation].self, forKey: .supportedOperations)
        self.permissions = try container.decodeIfPresent(PermissionsStatus.self, forKey: .permissions)
        self.enabledOperations = try container.decodeIfPresent(
            [HeimdallBridgeOperation].self,
            forKey: .enabledOperations)
        self.permissionTags = try container.decodeIfPresent(
            [String: [HeimdallBridgePermissionKind]].self,
            forKey: .permissionTags) ?? [:]
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(self.negotiatedVersion, forKey: .negotiatedVersion)
        try container.encode(self.hostKind, forKey: .hostKind)
        try container.encodeIfPresent(self.build, forKey: .build)
        try container.encode(self.supportedOperations, forKey: .supportedOperations)
        try container.encodeIfPresent(self.permissions, forKey: .permissions)
        try container.encodeIfPresent(self.enabledOperations, forKey: .enabledOperations)
        if !self.permissionTags.isEmpty {
            try container.encode(self.permissionTags, forKey: .permissionTags)
        }
    }
}

public enum HeimdallBridgeErrorCode: String, Codable, Sendable {
    case permissionDenied
    case notFound
    case timeout
    case invalidRequest
    case operationNotSupported
    case serverBusy
    case versionMismatch
    case unauthorizedClient
    case decodingFailed
    case internalError
}

public enum HeimdallBridgeErrorKind: String, Codable, Sendable {
    case elementNotFound
    case snapshotNotFound
    case snapshotStale
}

public struct HeimdallBridgeErrorEnvelope: Codable, Sendable, LocalizedError {
    public let code: HeimdallBridgeErrorCode
    public let message: String
    public let details: String?
    public let permission: HeimdallBridgePermissionKind?
    public let kind: HeimdallBridgeErrorKind?
    public let context: String?
    public let operationMayHaveCompleted: Bool

    private enum CodingKeys: String, CodingKey {
        case code
        case message
        case details
        case permission
        case kind
        case context
        case operationMayHaveCompleted
    }

    public init(
        code: HeimdallBridgeErrorCode,
        message: String,
        details: String? = nil,
        permission: HeimdallBridgePermissionKind? = nil,
        kind: HeimdallBridgeErrorKind? = nil,
        context: String? = nil,
        operationMayHaveCompleted: Bool = false)
    {
        self.code = code
        self.message = message
        self.details = details
        self.permission = permission
        self.kind = kind
        self.context = context
        self.operationMayHaveCompleted = operationMayHaveCompleted
    }

    public init(from decoder: any Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.code = try container.decode(HeimdallBridgeErrorCode.self, forKey: .code)
        self.message = try container.decode(String.self, forKey: .message)
        self.details = try container.decodeIfPresent(String.self, forKey: .details)
        self.permission = try container.decodeIfPresent(HeimdallBridgePermissionKind.self, forKey: .permission)
        self.context = try container.decodeIfPresent(String.self, forKey: .context)
        let rawKind = try container.decodeIfPresent(String.self, forKey: .kind)
        self.kind = rawKind.flatMap(HeimdallBridgeErrorKind.init(rawValue:))
        self.operationMayHaveCompleted = try container.decodeIfPresent(
            Bool.self,
            forKey: .operationMayHaveCompleted) ?? false
    }

    public func encode(to encoder: any Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(self.code, forKey: .code)
        try container.encode(self.message, forKey: .message)
        try container.encodeIfPresent(self.details, forKey: .details)
        try container.encodeIfPresent(self.permission, forKey: .permission)
        try container.encodeIfPresent(self.kind?.rawValue, forKey: .kind)
        try container.encodeIfPresent(self.context, forKey: .context)
        if self.operationMayHaveCompleted {
            try container.encode(true, forKey: .operationMayHaveCompleted)
        }
    }

    public var errorDescription: String? {
        self.message
    }
}

extension HeimdallBridgeErrorEnvelope: PendingSnapshotFailureDispositionProviding {
    public var mayCompleteSnapshotWorkAfterFailure: Bool {
        if self.operationMayHaveCompleted {
            return true
        }
        return switch self.code {
        case .timeout:
            true
        case .internalError:
            self.message == "Bridge host returned no response"
        case .decodingFailed:
            self.message == "Bridge host returned an invalid response"
        default:
            false
        }
    }
}
