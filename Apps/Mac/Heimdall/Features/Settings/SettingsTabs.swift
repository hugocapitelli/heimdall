import Foundation

enum HeimdallSettingsTab: Hashable, CaseIterable {
    case general
    case ai
    case visualizer
    case shortcuts
    case permissions
    case about

    var title: String {
        switch self {
        case .general: "General"
        case .ai: "AI"
        case .visualizer: "Visualizer"
        case .shortcuts: "Shortcuts"
        case .permissions: "Permissions"
        case .about: "About"
        }
    }
}

@MainActor
enum SettingsTabRouter {
    private static var pending: HeimdallSettingsTab?

    static func request(_ tab: HeimdallSettingsTab) {
        self.pending = tab
    }

    static func consumePending() -> HeimdallSettingsTab? {
        defer { self.pending = nil }
        return self.pending
    }
}

extension Notification.Name {
    static let heimdallSelectSettingsTab = Notification.Name("heimdallSelectSettingsTab")
}
