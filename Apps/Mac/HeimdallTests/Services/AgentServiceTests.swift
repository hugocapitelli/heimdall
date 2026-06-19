import Foundation
import Testing
@testable import Heimdall
@testable import HeimdallCore

@Suite(.tags(.services, .unit))
@MainActor
struct HeimdallAgentTests {
    let agent: HeimdallAgent
    let mockHeimdallSettings: HeimdallSettings
    let mockSessionStore: SessionStore

    init() {
        self.mockHeimdallSettings = HeimdallSettings()
        // Use isolated storage for tests
        let testDir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try? FileManager.default.createDirectory(at: testDir, withIntermediateDirectories: true)
        let storageURL = testDir.appendingPathComponent("test_sessions.json")
        self.mockSessionStore = SessionStore(storageURL: storageURL)
        let services = HeimdallServices()
        services.agent = nil
        self.agent = HeimdallAgent(
            settings: self.mockHeimdallSettings,
            sessionStore: self.mockSessionStore,
            services: services)
    }

    @Test
    func `Service requires API key to execute`() async throws {
        // No API key set
        self.mockHeimdallSettings.openAIAPIKey = ""

        await #expect(throws: AgentError.serviceUnavailable) {
            try await agent.executeTask("Test task")
        }
    }

    @Test
    func `Unavailable agent service does not create a session`() async {
        self.mockHeimdallSettings.openAIAPIKey = "sk-test-key"

        // Initially no sessions
        #expect(self.mockSessionStore.sessions.isEmpty)

        await #expect(throws: AgentError.serviceUnavailable) {
            try await self.agent.executeTask("Test task")
        }

        #expect(self.mockSessionStore.sessions.isEmpty)
    }

    @Test
    func `Current session starts empty`() {
        #expect(self.agent.currentSession == nil)
        #expect(self.agent.currentSessionId == nil)
        #expect(self.mockSessionStore.currentSession == nil)
    }
}

@MainActor
private func makeUnavailableAgent() -> (HeimdallAgent, HeimdallSettings, SessionStore) {
    let settings = HeimdallSettings()
    settings.openAIAPIKey = "sk-test-key"
    let testDir = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
    try? FileManager.default.createDirectory(at: testDir, withIntermediateDirectories: true)
    let storageURL = testDir.appendingPathComponent("test_sessions.json")
    let sessionStore = SessionStore(storageURL: storageURL)
    let services = HeimdallServices()
    services.agent = nil
    let agent = HeimdallAgent(
        settings: settings,
        sessionStore: sessionStore,
        services: services)
    return (agent, settings, sessionStore)
}

@Suite(.tags(.services, .unit, .fast))
@MainActor
struct AgentServiceErrorTests {
    @Test
    func `Empty task fails fast when agent service is unavailable`() async {
        let (agent, _, sessionStore) = makeUnavailableAgent()

        await #expect(throws: AgentError.serviceUnavailable) {
            try await agent.executeTask("")
        }
        #expect(sessionStore.sessions.isEmpty)
    }

    @Test(arguments: [
        String(repeating: "a", count: 1000),
        String(repeating: "word ", count: 500),
        String(repeating: "This is a very long task. ", count: 100),
    ])
    func `Very long task fails fast when agent service is unavailable`(longTask: String) async {
        let (agent, _, sessionStore) = makeUnavailableAgent()

        await #expect(throws: AgentError.serviceUnavailable) {
            try await agent.executeTask(longTask)
        }
        #expect(sessionStore.sessions.isEmpty)
    }
}
