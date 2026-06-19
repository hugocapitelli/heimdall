import Foundation

public struct HeimdallBridgeBrowserInfo: Codable, Sendable, Equatable {
    public let name: String
    public let bundleIdentifier: String
    public let processIdentifier: Int32
    public let version: String?
    public let channel: String

    public init(
        name: String,
        bundleIdentifier: String,
        processIdentifier: Int32,
        version: String?,
        channel: String)
    {
        self.name = name
        self.bundleIdentifier = bundleIdentifier
        self.processIdentifier = processIdentifier
        self.version = version
        self.channel = channel
    }
}

public struct HeimdallBridgeBrowserStatus: Codable, Sendable, Equatable {
    public let isConnected: Bool
    public let toolCount: Int
    public let detectedBrowsers: [HeimdallBridgeBrowserInfo]
    public let error: String?

    public init(
        isConnected: Bool,
        toolCount: Int,
        detectedBrowsers: [HeimdallBridgeBrowserInfo],
        error: String? = nil)
    {
        self.isConnected = isConnected
        self.toolCount = toolCount
        self.detectedBrowsers = detectedBrowsers
        self.error = error
    }
}

public struct HeimdallBridgeBrowserChannelRequest: Codable, Sendable, Equatable {
    public let channel: String?

    public init(channel: String? = nil) {
        self.channel = channel
    }
}

public struct HeimdallBridgeBrowserExecuteRequest: Codable, Sendable, Equatable {
    public let toolName: String
    public let arguments: [String: HeimdallBridgeJSONValue]
    public let channel: String?

    public init(
        toolName: String,
        arguments: [String: HeimdallBridgeJSONValue],
        channel: String? = nil)
    {
        self.toolName = toolName
        self.arguments = arguments
        self.channel = channel
    }
}

public struct HeimdallBridgeBrowserToolResponse: Codable, Sendable, Equatable {
    public let content: [HeimdallBridgeJSONValue]
    public let isError: Bool
    public let meta: HeimdallBridgeJSONValue?

    public init(content: [HeimdallBridgeJSONValue], isError: Bool, meta: HeimdallBridgeJSONValue?) {
        self.content = content
        self.isError = isError
        self.meta = meta
    }
}
