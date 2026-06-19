import Foundation
import HeimdallAutomationKit
import HeimdallBridge

@MainActor
public final class RemoteDesktopObservationService: DesktopObservationServiceProtocol {
    private let client: HeimdallBridgeClient

    public init(client: HeimdallBridgeClient) {
        self.client = client
    }

    public func observe(_ request: DesktopObservationRequest) async throws -> DesktopObservationResult {
        try await self.client.desktopObservation(request)
    }
}
