import Foundation
import HeimdallFoundation

@MainActor
final class LegacyScreenCaptureOperator: LegacyScreenCaptureOperating, @unchecked Sendable {
    let logger: CategoryLogger

    init(logger: CategoryLogger) {
        self.logger = logger
    }
}
