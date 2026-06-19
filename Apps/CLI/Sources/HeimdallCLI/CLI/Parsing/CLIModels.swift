import Commander
import Foundation
import HeimdallCore
import HeimdallFoundation

// MARK: - Image Capture Models

// Re-export HeimdallCore types
typealias SavedFile = HeimdallCore.SavedFile
typealias ImageCaptureData = HeimdallCore.ImageCaptureData

/// Extend HeimdallCore types to conform to Commander argument parsing for CLI usage
extension HeimdallCore.CaptureMode: @retroactive ExpressibleFromArgument {
    public init?(argument: String) {
        self.init(rawValue: argument.lowercased())
    }
}

extension HeimdallCore.ImageFormat: @retroactive ExpressibleFromArgument {
    public init?(argument: String) {
        self.init(rawValue: argument.lowercased())
    }
}

extension HeimdallCore.CaptureFocus: @retroactive ExpressibleFromArgument {
    public init?(argument: String) {
        self.init(rawValue: argument.lowercased())
    }
}

// MARK: - Application & Window Models

// Re-export HeimdallCore types
typealias ApplicationInfo = HeimdallCore.ApplicationInfo
typealias ApplicationListData = HeimdallCore.ApplicationListData
typealias WindowInfo = HeimdallCore.WindowInfo
typealias WindowBounds = HeimdallCore.WindowBounds
typealias TargetApplicationInfo = HeimdallCore.TargetApplicationInfo
typealias WindowListData = HeimdallCore.WindowListData

// MARK: - Window Specifier

/// Re-export WindowSpecifier from HeimdallCore
typealias WindowSpecifier = HeimdallCore.WindowSpecifier

// MARK: - Window Details Options

/// Re-export WindowDetailOption from HeimdallCore
typealias WindowDetailOption = HeimdallCore.WindowDetailOption

// MARK: - Window Management

/// Internal window representation with complete details.
///
/// Used internally for window operations, containing all available
/// information about a window including its Core Graphics identifier and bounds.
/// This is CLI-specific and not shared with HeimdallCore.
struct WindowData {
    let windowId: UInt32
    let title: String
    let bounds: CGRect
    let isOnScreen: Bool
    let windowIndex: Int
}

// MARK: - Error Types

/// Re-export CaptureError from HeimdallFoundation
typealias CaptureError = HeimdallFoundation.CaptureError
