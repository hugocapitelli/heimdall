import HeimdallAutomationKit

/// Narrow service surface required by `HeimdallBridgeServer`.
///
/// Bridge hosts (Heimdall.app, ClawdBot.app, or in-process callers) provide concrete
/// implementations for these services.
@MainActor
public protocol HeimdallBridgeServiceProviding: AnyObject, Sendable {
    var permissions: PermissionsService { get }
    var screenCapture: any ScreenCaptureServiceProtocol { get }
    var automation: any UIAutomationServiceProtocol { get }
    var windows: any WindowManagementServiceProtocol { get }
    var applications: any ApplicationServiceProtocol { get }
    var menu: any MenuServiceProtocol { get }
    var dock: any DockServiceProtocol { get }
    var dialogs: any DialogServiceProtocol { get }
    var snapshots: any SnapshotManagerProtocol { get }
    var desktopObservation: any DesktopObservationServiceProtocol { get }

    func browserStatus(channel: String?) async throws -> HeimdallBridgeBrowserStatus
    func browserConnect(channel: String?) async throws -> HeimdallBridgeBrowserStatus
    func browserDisconnect() async throws
    func browserExecute(_ request: HeimdallBridgeBrowserExecuteRequest) async throws
        -> HeimdallBridgeBrowserToolResponse
}

@MainActor
extension HeimdallBridgeServiceProviding {
    public func browserStatus(channel _: String?) async throws -> HeimdallBridgeBrowserStatus {
        throw HeimdallBridgeErrorEnvelope(
            code: .operationNotSupported,
            message: "Browser MCP is not supported by this bridge host")
    }

    public func browserConnect(channel _: String?) async throws -> HeimdallBridgeBrowserStatus {
        throw HeimdallBridgeErrorEnvelope(
            code: .operationNotSupported,
            message: "Browser MCP is not supported by this bridge host")
    }

    public func browserDisconnect() async throws {
        throw HeimdallBridgeErrorEnvelope(
            code: .operationNotSupported,
            message: "Browser MCP is not supported by this bridge host")
    }

    public func browserExecute(_: HeimdallBridgeBrowserExecuteRequest) async throws
    -> HeimdallBridgeBrowserToolResponse {
        throw HeimdallBridgeErrorEnvelope(
            code: .operationNotSupported,
            message: "Browser MCP is not supported by this bridge host")
    }
}
