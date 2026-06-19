import HeimdallAgentRuntime
import HeimdallAutomation
import HeimdallCore
import Testing

@MainActor
struct ToolRegistryContractTests {
    @Test
    func `Default services expose automation tools`() {
        let services = HeimdallServices()
        services.installAgentRuntimeDefaults()

        let tools = ToolRegistry.allTools(using: services)
        #expect(!tools.isEmpty)
    }

    @Test
    func `installAgentRuntimeDefaults feeds MCP context`() {
        let services = HeimdallServices()
        services.installAgentRuntimeDefaults()

        let context = MCPToolContext.shared
        #expect(ObjectIdentifier(context.automation as AnyObject) ==
            ObjectIdentifier(services.automation as AnyObject))
    }
}
