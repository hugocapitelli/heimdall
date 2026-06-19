import HeimdallBridge
import Testing

struct HeimdallBridgeConstantsTests {
    @Test
    func `Heimdall host sockets have distinct roles`() {
        #expect(HeimdallBridgeConstants.heimdallSocketPath.hasSuffix("/Heimdall/bridge.sock"))
        #expect(HeimdallBridgeConstants.daemonSocketPath.hasSuffix("/Heimdall/daemon.sock"))
    }

    @Test
    func `Claude socket path uses Application Support/Claude`() {
        #expect(HeimdallBridgeConstants.claudeSocketPath.hasSuffix("/Claude/bridge.sock"))
    }
}
