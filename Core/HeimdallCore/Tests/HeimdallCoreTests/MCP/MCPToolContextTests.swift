import HeimdallCore
import HeimdallFoundation
import Testing

struct MCPToolContextTests {
    @Test
    func `exposes heimdall services by default`() async {
        await self.installDefaults()
        let context = MCPToolContext.shared
        #expect(context.automation !== nil)
        #expect(context.menu !== nil)
    }

    @Test
    @MainActor
    func `context uses injected services`() async {
        let injectedServices = await MainActor.run { HeimdallServices() }
        let context = await MainActor.run { MCPToolContext(services: injectedServices) }

        #expect(ObjectIdentifier(context.menu as AnyObject) ==
            ObjectIdentifier(injectedServices.menu as AnyObject))
        #expect(ObjectIdentifier(context.automation as AnyObject) ==
            ObjectIdentifier(injectedServices.automation as AnyObject))
    }

    @Test
    func `task local override restores shared value`() async throws {
        await self.installDefaults()
        let baselineContext = MCPToolContext.shared
        let overrideContext = try await MainActor.run {
            MCPToolContext(services: HeimdallServices())
        }

        try await MCPToolContext.withContext(overrideContext) {
            let inside = MCPToolContext.shared
            #expect(ObjectIdentifier(inside.automation as AnyObject) ==
                ObjectIdentifier(overrideContext.automation as AnyObject))
        }

        let after = MCPToolContext.shared
        #expect(ObjectIdentifier(after.automation as AnyObject) ==
            ObjectIdentifier(baselineContext.automation as AnyObject))
    }

    @MainActor
    private func installDefaults() {
        let services = HeimdallServices()
        services.installAgentRuntimeDefaults()
    }
}
