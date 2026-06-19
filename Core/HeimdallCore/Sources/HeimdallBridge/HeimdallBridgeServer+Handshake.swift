import Foundation
import HeimdallAutomationKit
import HeimdallFoundation

@MainActor
extension HeimdallBridgeServer {
    static func invalidRequest(for request: HeimdallBridgeRequest) -> HeimdallBridgeErrorEnvelope {
        HeimdallBridgeErrorEnvelope(
            code: .invalidRequest,
            message: "Unexpected request for operation \(request.operation.rawValue)")
    }

    func handleHandshake(
        _ payload: HeimdallBridgeHandshake,
        peer: HeimdallBridgePeer?) throws -> HeimdallBridgeResponse
    {
        let resolvedBundle = peer?.bundleIdentifier ?? payload.client.bundleIdentifier
        let resolvedTeam = peer?.teamIdentifier ?? payload.client.teamIdentifier

        guard self.supportedVersions.contains(payload.protocolVersion) else {
            throw HeimdallBridgeErrorEnvelope(
                code: .versionMismatch,
                message: """
                Bridge protocol \(payload.protocolVersion.major).\(payload.protocolVersion.minor) is not supported by \
                this host. Ask the user to relaunch Heimdall so the bridge host updates, then retry.
                """)
        }

        if let bundle = resolvedBundle,
           !self.allowlistedBundles.isEmpty,
           !self.allowlistedBundles.contains(bundle)
        {
            throw HeimdallBridgeErrorEnvelope(code: .unauthorizedClient, message: "Bundle \(bundle) is not authorized")
        }

        if let team = resolvedTeam,
           !self.allowlistedTeams.isEmpty,
           !self.allowlistedTeams.contains(team)
        {
            throw HeimdallBridgeErrorEnvelope(code: .unauthorizedClient, message: "Team \(team) is not authorized")
        }

        if let uid = peer?.userIdentifier, uid != getuid() {
            throw HeimdallBridgeErrorEnvelope(
                code: .unauthorizedClient,
                message: "UID \(uid) is not authorized for this listener")
        }

        if let pid = peer?.processIdentifier {
            let bundleDescription = resolvedBundle ?? "<unknown>"
            self.logger
                .debug(
                    "bridge handshake ok pid=\(pid, privacy: .public) bundle=\(bundleDescription, privacy: .public)")
        }

        let negotiated = min(
            max(payload.protocolVersion, self.supportedVersions.lowerBound),
            self.supportedVersions.upperBound)

        let permissions = self.currentPermissions(allowAppleScriptLaunch: false)
        let advertisedOps = Array(self.operationsCompatibleWithNegotiatedVersion(
            self.allowedOperationsToAdvertise(),
            negotiated)).sorted { $0.rawValue < $1.rawValue }
        var enabledOps = self.operationsCompatibleWithNegotiatedVersion(
            self.effectiveAllowedOperations(permissions: permissions),
            negotiated)
        var permissionTags = Dictionary(
            uniqueKeysWithValues: advertisedOps.map { op in
                (op.rawValue, Array(op.requiredPermissions).sorted { $0.rawValue < $1.rawValue })
            })
        let requestAwareTargetedClickVersion = HeimdallBridgeProtocolVersion(major: 1, minor: 9)
        if negotiated < requestAwareTargetedClickVersion,
           advertisedOps.contains(.targetedClick)
        {
            // Protocol 1.6...1.8 exposed only synthetic targeted clicks. Preserve that
            // permission contract for old clients even though 1.9 can use AX per request.
            permissionTags[HeimdallBridgeOperation.targetedClick.rawValue] = [.postEvent]
            if !permissions.postEvent {
                enabledOps.remove(.targetedClick)
            }
        }

        self.logger.debug(
            """
            Handshake advertised=\(advertisedOps.count, privacy: .public) \
            enabled=\(enabledOps.count, privacy: .public) \
            tags=\(permissionTags.count, privacy: .public)
            """)

        let response = HeimdallBridgeHandshakeResponse(
            negotiatedVersion: negotiated,
            hostKind: self.hostKind,
            build: HeimdallBridgeConstants.buildIdentifier,
            supportedOperations: advertisedOps,
            permissions: permissions,
            enabledOperations: Array(enabledOps).sorted { $0.rawValue < $1.rawValue },
            permissionTags: permissionTags)
        return .handshake(response)
    }

    func operationsCompatibleWithNegotiatedVersion(
        _ operations: Set<HeimdallBridgeOperation>,
        _ negotiated: HeimdallBridgeProtocolVersion) -> Set<HeimdallBridgeOperation>
    {
        HeimdallBridgeOperation.compatible(operations, with: negotiated)
    }

    func allowedOperationsToAdvertise() -> Set<HeimdallBridgeOperation> {
        var operations = self.allowedOperations
        if self.daemonControl == nil {
            operations.remove(.daemonStatus)
            operations.remove(.daemonStop)
            operations.remove(.relaunchApplicationWithOptions)
        }
        if (self.services.automation as? any TargetedHotkeyServiceProtocol)?.supportsTargetedHotkeys != true {
            operations.remove(.targetedHotkey)
        }
        if (self.services.automation as? any TargetedTypeServiceProtocol)?.supportsTargetedTypeActions != true {
            operations.remove(.targetedTypeActions)
        }
        if (self.services.automation as? any TargetedClickServiceProtocol)?.supportsTargetedClicks != true {
            operations.remove(.targetedClick)
        }
        if (self.services.automation as? any ExactWindowTargetedClickServiceProtocol)?
            .supportsExactWindowTargetedClicks != true
        {
            operations.remove(.exactWindowTargetedClick)
        }
        if self.services.automation as? any ElementActionAutomationServiceProtocol == nil {
            operations.remove(.setValue)
            operations.remove(.performAction)
        }
        if !self.services.snapshots.supportsImplicitLatestSnapshotInvalidation {
            operations.remove(.invalidateImplicitLatestSnapshot)
        }
        if !self.services.applications.supportsApplicationLaunchOptions {
            operations.remove(.launchApplicationWithOptions)
        }
        if !self.services.applications.supportsApplicationRelaunch {
            operations.remove(.relaunchApplicationWithOptions)
        }
        return operations
    }

    func effectiveAllowedOperations(permissions: PermissionsStatus) -> Set<HeimdallBridgeOperation> {
        let granted = Self.grantedPermissions(from: permissions)

        var operations = Set(
            self.allowedOperationsToAdvertise().filter { operation in
                operation.requiredPermissions.isSubset(of: granted)
            })

        // Targeted clicks support two alternative delivery paths. Permission tags model
        // conjunctive requirements, so keep the operation enabled when either path is usable.
        if !permissions.accessibility, !permissions.postEvent {
            operations.remove(.targetedClick)
            operations.remove(.exactWindowTargetedClick)
        }
        return operations
    }

    static func grantedPermissions(from permissions: PermissionsStatus) -> Set<HeimdallBridgePermissionKind> {
        var granted: Set<HeimdallBridgePermissionKind> = []
        if permissions.screenRecording {
            granted.insert(.screenRecording)
        }
        if permissions.accessibility {
            granted.insert(.accessibility)
        }
        if permissions.appleScript {
            granted.insert(.appleScript)
        }
        if permissions.postEvent {
            granted.insert(.postEvent)
        }

        return granted
    }

    func currentPermissions(allowAppleScriptLaunch: Bool = true) -> PermissionsStatus {
        self.permissionStatusEvaluator(allowAppleScriptLaunch)
            .withPostEvent(self.postEventAccessEvaluator())
    }

    static func bridgePermission(for error: HeimdallError) -> HeimdallBridgePermissionKind? {
        switch error {
        case .permissionDeniedAccessibility:
            .accessibility
        case .permissionDeniedScreenRecording:
            .screenRecording
        case .permissionDeniedEventSynthesizing:
            .postEvent
        default:
            nil
        }
    }
}
