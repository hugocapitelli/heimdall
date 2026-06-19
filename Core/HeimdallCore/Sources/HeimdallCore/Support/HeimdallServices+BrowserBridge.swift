import Foundation
import MCP
import HeimdallAgentRuntime
import HeimdallBridge
import TachikomaMCP

@MainActor
extension HeimdallServices {
    public func browserStatus(channel: String?) async throws -> HeimdallBridgeBrowserStatus {
        let status = await self.browser.status(channel: channel.flatMap(BrowserMCPChannel.init(rawValue:)))
        return Self.bridgeStatus(from: status)
    }

    public func browserConnect(channel: String?) async throws -> HeimdallBridgeBrowserStatus {
        let status = try await self.browser.connect(channel: channel.flatMap(BrowserMCPChannel.init(rawValue:)))
        return Self.bridgeStatus(from: status)
    }

    public func browserDisconnect() async throws {
        await self.browser.disconnect()
    }

    public func browserExecute(_ request: HeimdallBridgeBrowserExecuteRequest) async throws
        -> HeimdallBridgeBrowserToolResponse
    {
        let response = try await self.browser.execute(
            toolName: request.toolName,
            arguments: request.arguments.mapValues { $0.toAny() },
            channel: request.channel.flatMap(BrowserMCPChannel.init(rawValue:)))
        return try Self.bridgeToolResponse(from: response)
    }

    private static func bridgeStatus(from status: BrowserMCPStatus) -> HeimdallBridgeBrowserStatus {
        HeimdallBridgeBrowserStatus(
            isConnected: status.isConnected,
            toolCount: status.toolCount,
            detectedBrowsers: status.detectedBrowsers.map {
                HeimdallBridgeBrowserInfo(
                    name: $0.name,
                    bundleIdentifier: $0.bundleIdentifier,
                    processIdentifier: $0.processIdentifier,
                    version: $0.version,
                    channel: $0.channel.rawValue)
            },
            error: status.error)
    }

    private static func bridgeToolResponse(from response: ToolResponse) throws -> HeimdallBridgeBrowserToolResponse {
        let content = try response.content.map { try HeimdallBridgeJSONValue.fromCodable($0) }
        return try HeimdallBridgeBrowserToolResponse(
            content: content,
            isError: response.isError,
            meta: response.meta.map { try HeimdallBridgeJSONValue.fromCodable($0) })
    }
}

extension HeimdallBridgeJSONValue {
    static func fromCodable(_ value: some Encodable) throws -> HeimdallBridgeJSONValue {
        let data = try JSONEncoder().encode(value)
        let object = try JSONSerialization.jsonObject(with: data, options: [])
        return try self.fromAny(object)
    }

    static func fromAny(_ value: Any) throws -> HeimdallBridgeJSONValue {
        switch value {
        case is NSNull:
            return .null
        case let value as Bool:
            return .bool(value)
        case let value as Int:
            return .int(value)
        case let value as Double:
            return .double(value)
        case let value as NSNumber:
            if CFGetTypeID(value) == CFBooleanGetTypeID() {
                return .bool(value.boolValue)
            }
            let double = value.doubleValue
            if double.rounded() == double {
                return .int(value.intValue)
            }
            return .double(double)
        case let value as String:
            return .string(value)
        case let value as [Any]:
            return try .array(value.map { try self.fromAny($0) })
        case let value as [String: Any]:
            return try .object(value.mapValues { try self.fromAny($0) })
        default:
            return .string(String(describing: value))
        }
    }

    func toAny() -> Any {
        switch self {
        case .null:
            NSNull()
        case let .bool(value):
            value
        case let .int(value):
            value
        case let .double(value):
            value
        case let .string(value):
            value
        case let .array(value):
            value.map { $0.toAny() }
        case let .object(value):
            value.mapValues { $0.toAny() }
        }
    }
}
