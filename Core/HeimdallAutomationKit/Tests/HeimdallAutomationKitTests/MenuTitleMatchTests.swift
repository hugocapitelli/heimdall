import XCTest
@_spi(Testing) import HeimdallAutomationKit

final class MenuTitleMatchTests: XCTestCase {
    func testMenuTitleCandidatesContainNormalizedMatchesTrimmy() {
        let normalized = normalizedMenuTitle("Trimmy")
        XCTAssertNotNil(normalized)
        let matches = menuTitleCandidatesContainNormalized(
            ["Trimmy Settings", "Quit Trimmy"],
            normalizedTarget: normalized ?? "")
        XCTAssertTrue(matches)
    }

    func testMenuTitleCandidatesContainNormalizedRejectsUnrelated() {
        let normalized = normalizedMenuTitle("Trimmy")
        XCTAssertNotNil(normalized)
        let matches = menuTitleCandidatesContainNormalized(
            ["Settings", "Quit"],
            normalizedTarget: normalized ?? "")
        XCTAssertFalse(matches)
    }
}
