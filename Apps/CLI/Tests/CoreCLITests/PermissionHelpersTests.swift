import HeimdallBridge
import HeimdallCore
import Testing
@testable import HeimdallCLI

struct PermissionHelpersTests {
    @Test
    @MainActor
    func `interactive permission request marks mutation before execution and invalidates latest`() async throws {
        let snapshots = InMemorySnapshotManager()
        let explicitSnapshot = try await snapshots.createSnapshot()
        let tracker = InteractionMutationTracker()
        let runtime = CommandRuntime(
            configuration: .init(
                verbose: false,
                jsonOutput: true,
                logLevel: nil,
                captureEnginePreference: nil,
                inputStrategy: nil
            ),
            services: HeimdallServices(snapshotManager: snapshots),
            interactionMutationTracker: tracker
        )
        var mutationWasMarkedBeforeRequest = false

        let result = try await CommanderRuntimeExecutor.runWithImplicitSnapshotInvalidation(
            using: runtime,
            required: true
        ) {
            await PermissionHelpers.performInteractivePermissionRequest(using: runtime) {
                mutationWasMarkedBeforeRequest = tracker.mutationStartedAt != nil
                return 42
            }
        }

        #expect(result == 42)
        #expect(mutationWasMarkedBeforeRequest)
        #expect(await snapshots.getMostRecentSnapshot() == nil)
        #expect(try await snapshots.listSnapshots().map(\.id) == [explicitSnapshot])
    }

    @Test
    func `permission bridge follows the runtime daemon socket`() {
        let paths = PermissionHelpers.remotePermissionSocketPaths(
            explicitSocket: nil,
            environment: ["HEIMDALL_DAEMON_SOCKET": "/tmp/custom-daemon.sock"]
        )

        #expect(paths == ["/tmp/custom-daemon.sock"])
    }

    @Test
    func `permission bridge includes the default legacy runtime fallback`() throws {
        let paths = PermissionHelpers.remotePermissionSocketPaths(
            explicitSocket: nil,
            environment: [:]
        )

        let buildScopedPath = DaemonLaunchPolicy.buildScopedDaemonSocketPath(
            daemonSocketPath: HeimdallBridgeConstants.daemonSocketPath,
            runtimeBuildIdentity: DaemonLaunchPolicy.runtimeBuildIdentity()
        )
        #expect(try paths == [
            HeimdallBridgeConstants.daemonSocketPath,
            #require(buildScopedPath),
            HeimdallBridgeConstants.heimdallSocketPath,
        ])
    }

    @Test
    func `permission bridge explicit socket overrides the daemon`() {
        let paths = PermissionHelpers.remotePermissionSocketPaths(
            explicitSocket: "/tmp/explicit.sock",
            environment: ["HEIMDALL_DAEMON_SOCKET": "/tmp/custom-daemon.sock"]
        )

        #expect(paths == ["/tmp/explicit.sock"])
    }

    @Test
    func `bridge hint explains remote screen recording denial`() {
        let response = PermissionHelpers.PermissionStatusResponse(
            source: "bridge",
            permissions: [
                PermissionHelpers.PermissionInfo(
                    name: "Screen Recording",
                    isRequired: true,
                    isGranted: false,
                    grantInstructions: "System Settings > Privacy & Security > Screen Recording"
                ),
                PermissionHelpers.PermissionInfo(
                    name: "Accessibility",
                    isRequired: true,
                    isGranted: true,
                    grantInstructions: "System Settings > Privacy & Security > Accessibility"
                ),
            ]
        )

        let hint = PermissionHelpers.bridgeScreenRecordingHint(for: response)

        #expect(hint?.contains("selected Heimdall Bridge host") == true)
        #expect(hint?.contains("--no-remote --capture-engine cg") == true)
    }

    @Test
    func `bridge hint stays quiet for local screen recording denial`() {
        let response = PermissionHelpers.PermissionStatusResponse(
            source: "local",
            permissions: [
                PermissionHelpers.PermissionInfo(
                    name: "Screen Recording",
                    isRequired: true,
                    isGranted: false,
                    grantInstructions: "System Settings > Privacy & Security > Screen Recording"
                ),
            ]
        )

        #expect(PermissionHelpers.bridgeScreenRecordingHint(for: response) == nil)
    }
}
