import Foundation
import HeimdallCore

// MARK: - Time Formatting Helpers

/// Re-export the formatDuration function from HeimdallCore for backward compatibility
public func formatDuration(_ seconds: TimeInterval) -> String {
    HeimdallCore.formatDuration(seconds)
}

/// Format a date as a human-readable time ago string
public func formatTimeAgo(_ date: Date, from now: Date = Date()) -> String {
    HeimdallCore.formatTimeAgo(date, from: now)
}
