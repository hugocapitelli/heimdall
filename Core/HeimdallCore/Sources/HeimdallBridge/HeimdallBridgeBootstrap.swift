import Foundation
import HeimdallAutomationKit

@MainActor
public enum HeimdallBridgeBootstrap {
    @discardableResult
    public static func startHost(
        services: any HeimdallBridgeServiceProviding,
        hostKind: HeimdallBridgeHostKind,
        socketPath: String,
        allowlistedTeams: Set<String>,
        allowlistedBundles: Set<String>,
        daemonControl: (any HeimdallDaemonControlProviding)? = nil,
        allowedOperations: Set<HeimdallBridgeOperation> = HeimdallBridgeOperation.remoteDefaultAllowlist,
        maxMessageBytes: Int = 64 * 1024 * 1024,
        requestTimeoutSec: TimeInterval = 10) -> HeimdallBridgeHost
    {
        let server = HeimdallBridgeServer(
            services: services,
            hostKind: hostKind,
            allowlistedTeams: allowlistedTeams,
            allowlistedBundles: allowlistedBundles,
            allowedOperations: allowedOperations,
            daemonControl: daemonControl,
            desktopMutationWatermarkStore: DesktopMutationWatermarkStore())
        let host = HeimdallBridgeHost(
            socketPath: socketPath,
            server: server,
            maxMessageBytes: maxMessageBytes,
            allowedTeamIDs: allowlistedTeams,
            requestTimeoutSec: requestTimeoutSec)
        Task {
            await host.start()
        }
        return host
    }

    @discardableResult
    public static func startHostChecked(
        services: any HeimdallBridgeServiceProviding,
        hostKind: HeimdallBridgeHostKind,
        socketPath: String,
        allowlistedTeams: Set<String>,
        allowlistedBundles: Set<String>,
        daemonControl: (any HeimdallDaemonControlProviding)? = nil,
        allowedOperations: Set<HeimdallBridgeOperation> = HeimdallBridgeOperation.remoteDefaultAllowlist,
        maxMessageBytes: Int = 64 * 1024 * 1024,
        requestTimeoutSec: TimeInterval = 10) async throws -> HeimdallBridgeHost
    {
        let server = HeimdallBridgeServer(
            services: services,
            hostKind: hostKind,
            allowlistedTeams: allowlistedTeams,
            allowlistedBundles: allowlistedBundles,
            allowedOperations: allowedOperations,
            daemonControl: daemonControl,
            desktopMutationWatermarkStore: DesktopMutationWatermarkStore())
        let host = HeimdallBridgeHost(
            socketPath: socketPath,
            server: server,
            maxMessageBytes: maxMessageBytes,
            allowedTeamIDs: allowlistedTeams,
            requestTimeoutSec: requestTimeoutSec)
        try await host.startChecked()
        return host
    }
}
