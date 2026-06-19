import Darwin
import Testing
@testable import HeimdallCLI

struct ClickCommandCoordsCrashRegressionTests {
    @Test
    @MainActor
    func `click --coords ',' returns failure (no crash)`() async {
        let status = await executeHeimdallCLI(arguments: ["heimdall", "click", "--coords", ",", "--json"])
        #expect(status == EXIT_FAILURE)
    }
}
