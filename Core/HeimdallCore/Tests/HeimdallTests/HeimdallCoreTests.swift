import Testing
@testable import HeimdallAgentRuntime
@testable import HeimdallAutomation
@testable import HeimdallCore
@testable import HeimdallVisualizer

@Test
func `configuration manager`() {
    let manager = ConfigurationManager.shared
    let providers = manager.getAIProviders()
    #expect(!providers.isEmpty)
}
