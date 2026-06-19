import Testing

struct InputAutomationSafetyTests {
    @Test
    func `allows bundled Playground apps by default`() {
        #expect(InputAutomationSafety.isAllowedFrontmostApplication(
            bundleIdentifier: "ventures.eximia.heimdall.playground",
            environment: [:]))
        #expect(InputAutomationSafety.isAllowedFrontmostApplication(
            bundleIdentifier: "ventures.eximia.heimdall.playground.debug",
            environment: [:]))
        #expect(InputAutomationSafety.isAllowedFrontmostApplication(
            bundleIdentifier: "ventures.eximia.heimdall.heimdall.testhost",
            environment: [:]))
    }

    @Test
    func `rejects unrelated frontmost app by default`() {
        #expect(!InputAutomationSafety.isAllowedFrontmostApplication(
            bundleIdentifier: "com.apple.TextEdit",
            environment: [:]))
    }

    @Test
    func `custom allowed bundle list replaces defaults`() {
        let environment = [
            "HEIMDALL_INPUT_AUTOMATION_ALLOWED_BUNDLE_IDS": "com.example.SafeHost, com.example.Other",
        ]

        #expect(InputAutomationSafety.isAllowedFrontmostApplication(
            bundleIdentifier: "com.example.SafeHost",
            environment: environment))
        #expect(!InputAutomationSafety.isAllowedFrontmostApplication(
            bundleIdentifier: "ventures.eximia.heimdall.playground",
            environment: environment))
    }

    @Test
    func `explicit unsafe override allows any frontmost app`() {
        let environment = ["HEIMDALL_ALLOW_UNSAFE_INPUT_AUTOMATION": "true"]

        #expect(InputAutomationSafety.canRunInCurrentDesktopSession(
            environment: environment,
            frontmostApplication: nil))
    }
}
