import Foundation
import os.log
import HeimdallAutomationKit
import HeimdallFoundation

public actor HeimdallBridgeClient {
    let socketPath: String
    let maxResponseBytes: Int
    let requestTimeoutSec: TimeInterval
    let encoder: JSONEncoder
    let decoder: JSONDecoder
    let logger = Logger(subsystem: "ventures.eximia.heimdall.bridge", category: "client")

    public init(
        socketPath: String = HeimdallBridgeConstants.heimdallSocketPath,
        maxResponseBytes: Int = 64 * 1024 * 1024,
        requestTimeoutSec: TimeInterval = 10,
        encoder: JSONEncoder = .heimdallBridgeEncoder(),
        decoder: JSONDecoder = .heimdallBridgeDecoder())
    {
        self.socketPath = socketPath
        self.maxResponseBytes = maxResponseBytes
        self.requestTimeoutSec = requestTimeoutSec
        self.encoder = encoder
        self.decoder = decoder
    }

    @discardableResult
    public func handshake(
        client: HeimdallBridgeClientIdentity,
        requestedHost: HeimdallBridgeHostKind? = nil,
        protocolVersion: HeimdallBridgeProtocolVersion = HeimdallBridgeConstants.protocolVersion)
        async throws -> HeimdallBridgeHandshakeResponse
    {
        do {
            return try await self.performHandshake(
                client: client,
                requestedHost: requestedHost,
                protocolVersion: protocolVersion)
        } catch let envelope as HeimdallBridgeErrorEnvelope
            where envelope.code == .versionMismatch &&
            protocolVersion == HeimdallBridgeConstants.protocolVersion &&
            HeimdallBridgeConstants.minimumProtocolVersion < HeimdallBridgeConstants.protocolVersion
        {
            var version = HeimdallBridgeProtocolVersion(
                major: HeimdallBridgeConstants.protocolVersion.major,
                minor: HeimdallBridgeConstants.protocolVersion.minor - 1)
            while version >= HeimdallBridgeConstants.minimumProtocolVersion {
                do {
                    return try await self.performHandshake(
                        client: client,
                        requestedHost: requestedHost,
                        protocolVersion: version)
                } catch let fallbackEnvelope as HeimdallBridgeErrorEnvelope
                    where fallbackEnvelope.code == .versionMismatch
                {
                    version = HeimdallBridgeProtocolVersion(major: version.major, minor: version.minor - 1)
                    continue
                }
            }
            throw envelope
        }
    }

    private func performHandshake(
        client: HeimdallBridgeClientIdentity,
        requestedHost: HeimdallBridgeHostKind?,
        protocolVersion: HeimdallBridgeProtocolVersion) async throws -> HeimdallBridgeHandshakeResponse
    {
        let payload = HeimdallBridgeHandshake(
            protocolVersion: protocolVersion,
            client: client,
            requestedHostKind: requestedHost)
        let response = try await self.send(.handshake(payload))

        switch response {
        case let .handshake(handshake):
            return handshake
        case let .error(envelope):
            throw envelope
        default:
            throw HeimdallBridgeErrorEnvelope(code: .invalidRequest, message: "Unexpected handshake response")
        }
    }
}
