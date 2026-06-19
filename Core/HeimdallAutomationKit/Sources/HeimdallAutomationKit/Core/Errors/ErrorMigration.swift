import Foundation
import HeimdallFoundation

// MARK: - Error Migration Support

/// Temporary struct to support gradual migration from struct-based errors to HeimdallError
public struct NotFoundError {
    public let code: StandardErrorCode
    public let userMessage: String
    public let context: [String: String]

    public init(code: StandardErrorCode, userMessage: String, context: [String: String]) {
        self.code = code
        self.userMessage = userMessage
        self.context = context
    }

    /// Factory methods that return HeimdallError
    public static func application(_ identifier: String) -> HeimdallError {
        .appNotFound(identifier)
    }

    public static func window(app: String, index: Int? = nil) -> HeimdallError {
        .windowNotFound()
    }

    public static func element(_ description: String) -> HeimdallError {
        .elementNotFound(description)
    }

    public static func snapshot(_ id: String) -> HeimdallError {
        .snapshotNotFound(id)
    }
}

/// Make NotFoundError throwable by converting to HeimdallError
extension NotFoundError: Error {
    public var asHeimdallError: HeimdallError {
        switch self.code {
        case .applicationNotFound:
            if let app = context["identifier"] ?? context["app"] {
                return .appNotFound(app)
            }
            return .operationError(message: self.userMessage)
        case .windowNotFound:
            return .windowNotFound(criteria: nil)
        case .elementNotFound:
            if let element = context["element"] {
                return .elementNotFound(element)
            }
            return .operationError(message: self.userMessage)
        case .snapshotNotFound:
            if let id = context["snapshot_id"] {
                return .snapshotNotFound(id)
            }
            return .operationError(message: self.userMessage)
        case .sessionNotFound:
            if let id = context["session_id"] {
                return .sessionNotFound(id)
            }
            return .operationError(message: self.userMessage)
        case .menuNotFound:
            if let app = context["application"] {
                return .menuNotFound(app)
            }
            return .operationError(message: self.userMessage)
        default:
            return .operationError(message: self.userMessage)
        }
    }
}

/// Temporary struct for ValidationError migration
public struct LegacyValidationError {
    public let code: StandardErrorCode
    public let userMessage: String
    public let context: [String: String]

    public init(code: StandardErrorCode, userMessage: String, context: [String: String]) {
        self.code = code
        self.userMessage = userMessage
        self.context = context
    }

    public static func invalidInput(field: String, reason: String) -> HeimdallError {
        HeimdallError.invalidInput(field: field, reason: reason)
    }

    public static func invalidCoordinates(x: Double, y: Double) -> HeimdallError {
        HeimdallError.invalidCoordinates(x: x, y: y)
    }

    public static func ambiguousAppIdentifier(_ identifier: String, matches: [String]) -> HeimdallError {
        HeimdallError.ambiguousAppIdentifier(identifier, matches: matches)
    }
}

/// Make ValidationError throwable
extension LegacyValidationError: Error {
    public var asHeimdallError: HeimdallError {
        switch self.code {
        case .invalidInput:
            return .invalidInput(self.userMessage)
        case .invalidCoordinates:
            return .invalidCoordinates
        case .ambiguousAppIdentifier:
            if let id = context["identifier"],
               let matches = context["matches"]?.split(separator: ",").map(String.init)
            {
                return .ambiguousAppIdentifier(id, suggestions: matches)
            }
            return .operationError(message: self.userMessage)
        default:
            return .operationError(message: self.userMessage)
        }
    }
}

/// Temporary struct for PermissionError migration
public enum PermissionError {
    public static func screenRecording() -> HeimdallError {
        .permissionDeniedScreenRecording
    }

    public static func accessibility() -> HeimdallError {
        .permissionDeniedAccessibility
    }
}
