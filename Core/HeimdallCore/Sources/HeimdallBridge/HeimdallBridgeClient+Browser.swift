extension HeimdallBridgeClient {
    public func browserStatus(channel: String?) async throws -> HeimdallBridgeBrowserStatus {
        let response = try await self.send(.browserStatus(HeimdallBridgeBrowserChannelRequest(channel: channel)))
        switch response {
        case let .browserStatus(status):
            return status
        default:
            throw HeimdallBridgeErrorEnvelope(code: .invalidRequest, message: "Unexpected browser status response")
        }
    }

    public func browserConnect(channel: String?) async throws -> HeimdallBridgeBrowserStatus {
        let response = try await self.send(.browserConnect(HeimdallBridgeBrowserChannelRequest(channel: channel)))
        switch response {
        case let .browserStatus(status):
            return status
        default:
            throw HeimdallBridgeErrorEnvelope(code: .invalidRequest, message: "Unexpected browser connect response")
        }
    }

    public func browserDisconnect() async throws {
        try await self.sendExpectOK(.browserDisconnect)
    }

    public func browserExecute(_ request: HeimdallBridgeBrowserExecuteRequest) async throws
        -> HeimdallBridgeBrowserToolResponse
    {
        let response = try await self.send(.browserExecute(request))
        switch response {
        case let .browserToolResponse(result):
            return result
        default:
            throw HeimdallBridgeErrorEnvelope(code: .invalidRequest, message: "Unexpected browser tool response")
        }
    }
}
