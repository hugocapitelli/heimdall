import Commander
import HeimdallBridge
import Testing
@testable import HeimdallCLI

@Suite(.tags(.safe))
struct DaemonCommandTests {
    @Test
    func `DaemonCommand description`() {
        let config = DaemonCommand.commandDescription
        #expect(config.commandName == "daemon")
        #expect(config.abstract == "Manage the headless Heimdall daemon")
        #expect(config.subcommands.count == 4)
    }

    @Test
    func `Daemon start defaults`() throws {
        let command = try DaemonCommand.Start.parse([])
        #expect(command.bridgeSocket == nil)
        #expect(command.pollIntervalMs == nil)
        #expect(command.waitSeconds == 3)
    }

    @Test
    func `Daemon stop defaults`() throws {
        let command = try DaemonCommand.Stop.parse([])
        #expect(command.bridgeSocket == nil)
        #expect(command.waitSeconds == DaemonControlClient.defaultShutdownWaitSeconds)
    }

    @Test
    func `Daemon status defaults`() throws {
        let command = try DaemonCommand.Status.parse([])
        #expect(command.bridgeSocket == nil)
    }

    @Test
    func `Daemon run parsing`() throws {
        let args = [
            "--mode",
            "auto",
            "--bridge-socket",
            "/tmp/heimdall.sock",
            "--poll-interval-ms",
            "500",
            "--idle-timeout-seconds",
            "2.5",
        ]
        let command = try DaemonCommand.Run.parse(args)
        #expect(command.mode == "auto")
        #expect(command.bridgeSocket == "/tmp/heimdall.sock")
        #expect(command.pollIntervalMs == 500)
        #expect(command.idleTimeoutSeconds == 2.5)
    }

    @Test
    func `standalone MCP daemon mode is rejected`() {
        #expect(throws: ValidationError.self) {
            try DaemonCommand.Run.configuration(
                mode: "mcp",
                bridgeSocket: nil,
                pollInterval: 1,
                idleTimeoutSeconds: nil
            )
        }
    }

    @Test
    func `legacy migration accepts daemon status only`() {
        let bridge = HeimdallDaemonBridgeStatus(
            socketPath: "/tmp/bridge.sock",
            hostKind: .onDemand,
            allowedOperations: [.daemonStatus, .daemonStop]
        )
        let daemon = HeimdallDaemonStatus(
            running: true,
            mode: .manual,
            bridge: bridge,
            supportsConditionalStop: true
        )
        let legacyMCPDaemon = HeimdallDaemonStatus(
            running: true,
            mode: .mcp,
            bridge: HeimdallDaemonBridgeStatus(
                socketPath: "/tmp/bridge.sock",
                hostKind: .inProcess,
                allowedOperations: [.daemonStatus, .daemonStop]
            )
        )
        let appHost = HeimdallDaemonStatus(
            running: true,
            mode: nil,
            bridge: HeimdallDaemonBridgeStatus(
                socketPath: "/tmp/bridge.sock",
                hostKind: .gui,
                allowedOperations: [.permissionsStatus]
            )
        )

        #expect(DaemonControlClient.isControllableDaemonStatus(daemon))
        #expect(DaemonControlClient.isControllableDaemonStatus(legacyMCPDaemon))
        #expect(!DaemonControlClient.isControllableDaemonStatus(appHost))
        #expect(DaemonControlClient.isReusableDaemonStatus(daemon))
        #expect(!DaemonControlClient.isReusableDaemonStatus(legacyMCPDaemon))
        #expect(!DaemonControlClient.isReusableDaemonStatus(appHost))
        #expect(DaemonControlClient.migrationMode(for: daemon) == .manual)
        #expect(DaemonControlClient.migrationMode(for: legacyMCPDaemon) == nil)
        #expect(DaemonControlClient.migrationMode(for: appHost) == nil)
        #expect(DaemonControlClient.supportsSafeMigration(daemon))
        #expect(!DaemonControlClient.supportsSafeMigration(legacyMCPDaemon))

        let autoDaemon = HeimdallDaemonStatus(
            running: true,
            mode: .auto,
            bridge: bridge,
            supportsConditionalStop: true
        )
        #expect(DaemonControlClient.migrationMode(for: autoDaemon) == .auto)
        #expect(DaemonControlClient.isIdleForMigration(autoDaemon))

        let busyDaemon = HeimdallDaemonStatus(
            running: true,
            mode: .auto,
            bridge: bridge,
            activity: HeimdallDaemonActivityStatus(
                activeRequests: 1,
                lastActivityAt: nil,
                idleTimeoutSeconds: 300,
                idleExitAt: nil
            ),
            supportsConditionalStop: true
        )
        #expect(!DaemonControlClient.isIdleForMigration(busyDaemon))
    }

    @Test
    func `legacy stop race uses current socket owner compatibility`() {
        let initiallyCompatibleLegacy = Self.target(
            role: .legacyDefault,
            socketPath: HeimdallBridgeConstants.heimdallSocketPath,
            mode: .auto,
            current: true
        ).status
        let replacementIncompatibleLegacy = Self.target(
            role: .legacyDefault,
            socketPath: HeimdallBridgeConstants.heimdallSocketPath,
            mode: .auto,
            current: false
        ).status
        let replacementCompatibleLegacy = Self.target(
            role: .legacyDefault,
            socketPath: HeimdallBridgeConstants.heimdallSocketPath,
            mode: .auto,
            current: true
        ).status

        #expect(DaemonLaunchPolicy.legacyStopRaceResolution(for: initiallyCompatibleLegacy) ==
            .useLegacy(socketPath: HeimdallBridgeConstants.heimdallSocketPath))
        #expect(DaemonLaunchPolicy.legacyStopRaceResolution(for: replacementIncompatibleLegacy) == .keepReplacement)
        #expect(DaemonLaunchPolicy.legacyStopRaceResolution(for: replacementCompatibleLegacy) ==
            .useLegacy(socketPath: HeimdallBridgeConstants.heimdallSocketPath))
    }

    @Test
    func `failed replacement launch refreshes legacy socket owner before fallback`() async {
        let replacementIncompatibleLegacy = Self.target(
            role: .legacyDefault,
            socketPath: HeimdallBridgeConstants.heimdallSocketPath,
            mode: .auto,
            current: false
        ).status
        var refreshCount = 0

        let fallback = await DaemonLaunchPolicy.compatibleLegacyFallbackSocketPath {
            refreshCount += 1
            return replacementIncompatibleLegacy
        }

        #expect(refreshCount == 1)
        #expect(fallback == nil)
    }

    @Test
    func `failed replacement cleanup keeps a reusable replacement`() {
        let replacementSocketPath = "/tmp/replacement.sock"
        let selected = DaemonLaunchPolicy.legacyStopRaceSocketPath(
            replacementCleanupSucceeded: false,
            replacementIsReusable: true,
            legacySocketPath: HeimdallBridgeConstants.heimdallSocketPath,
            replacementSocketPath: replacementSocketPath
        )

        #expect(selected == replacementSocketPath)
        #expect(DaemonLaunchPolicy.legacyStopRaceSocketPath(
            replacementCleanupSucceeded: true,
            replacementIsReusable: false,
            legacySocketPath: HeimdallBridgeConstants.heimdallSocketPath,
            replacementSocketPath: replacementSocketPath
        ) == HeimdallBridgeConstants.heimdallSocketPath)
    }

    @Test
    func `old default daemon does not mask current scoped status`() throws {
        let oldDefault = Self.target(
            role: .defaultDaemon,
            socketPath: "/tmp/default.sock",
            mode: .manual,
            current: false
        )
        let scoped = Self.target(
            role: .buildScopedDaemon,
            socketPath: "/tmp/scoped.sock",
            mode: .manual,
            current: true
        )

        let selected = try #require(DaemonControlPlanner.preferredStatusTarget(
            [oldDefault, scoped],
            explicitSocket: nil
        ))

        #expect(selected.client.socketPath == "/tmp/scoped.sock")
        #expect(DaemonControlPlanner.additionalSocketPaths(
            in: [oldDefault, scoped],
            excluding: selected
        ) == ["/tmp/default.sock"])
    }

    @Test
    func `historical scoped socket discovery rejects unrelated files`() {
        let daemonSocketPath = "/tmp/heimdall/daemon.sock"
        let currentSocketPath = "/tmp/heimdall/daemon-aaaaaaaaaaaaaaaa.sock"
        let candidates = [
            DaemonSocketFileCandidate(
                path: "/tmp/heimdall/daemon-bbbbbbbbbbbbbbbb.sock",
                isSocket: true,
                ownerUID: 501
            ),
            DaemonSocketFileCandidate(path: currentSocketPath, isSocket: true, ownerUID: 501),
            DaemonSocketFileCandidate(
                path: "/tmp/heimdall/daemon-cccccccccccccccc.sock",
                isSocket: false,
                ownerUID: 501
            ),
            DaemonSocketFileCandidate(
                path: "/tmp/heimdall/daemon-dddddddddddddddd.sock",
                isSocket: true,
                ownerUID: 502
            ),
            DaemonSocketFileCandidate(
                path: "/tmp/other/daemon-eeeeeeeeeeeeeeee.sock",
                isSocket: true,
                ownerUID: 501
            ),
            DaemonSocketFileCandidate(
                path: "/tmp/heimdall/unrelated.sock",
                isSocket: true,
                ownerUID: 501
            ),
            DaemonSocketFileCandidate(
                path: "/tmp/heimdall/daemon-ABCDEF0123456789.sock",
                isSocket: true,
                ownerUID: 501
            ),
        ]

        #expect(DaemonControlResolver.historicalBuildScopedSocketPaths(
            daemonSocketPath: daemonSocketPath,
            currentBuildScopedSocketPath: currentSocketPath,
            candidates: candidates,
            currentUID: 501
        ) == ["/tmp/heimdall/daemon-bbbbbbbbbbbbbbbb.sock"])
    }

    @Test
    func `historical scoped target validation rejects spoofed daemon identity`() {
        let socketPath = "/tmp/heimdall/daemon-bbbbbbbbbbbbbbbb.sock"
        let valid = Self.target(
            role: .buildScopedDaemon,
            socketPath: socketPath,
            mode: .manual,
            current: false
        )
        let mismatchedPath = Self.target(
            role: .buildScopedDaemon,
            socketPath: socketPath,
            mode: .manual,
            current: false,
            reportedSocketPath: "/tmp/heimdall/daemon-cccccccccccccccc.sock"
        )
        let wrongHost = Self.target(
            role: .buildScopedDaemon,
            socketPath: socketPath,
            mode: .manual,
            current: false,
            hostKind: .gui
        )
        let unsafe = Self.target(
            role: .buildScopedDaemon,
            socketPath: socketPath,
            mode: .manual,
            current: false,
            supportsConditionalStop: false
        )

        #expect(DaemonControlResolver.isValidatedHistoricalTarget(
            status: valid.status,
            socketPath: socketPath
        ))
        #expect(!DaemonControlResolver.isValidatedHistoricalTarget(
            status: mismatchedPath.status,
            socketPath: socketPath
        ))
        #expect(!DaemonControlResolver.isValidatedHistoricalTarget(
            status: wrongHost.status,
            socketPath: socketPath
        ))
        #expect(!DaemonControlResolver.isValidatedHistoricalTarget(
            status: unsafe.status,
            socketPath: socketPath
        ))
    }

    @Test
    func `compatible historical daemon wins over incompatible historical candidate`() throws {
        let incompatible = Self.target(
            role: .buildScopedDaemon,
            socketPath: "/tmp/heimdall/daemon-bbbbbbbbbbbbbbbb.sock",
            mode: .manual,
            current: false
        )
        let compatible = Self.target(
            role: .buildScopedDaemon,
            socketPath: "/tmp/heimdall/daemon-cccccccccccccccc.sock",
            mode: .manual,
            current: true
        )

        let selected = try #require(DaemonControlPlanner.preferredStatusTarget(
            [incompatible, compatible],
            explicitSocket: nil
        ))

        #expect(selected.client.socketPath == compatible.client.socketPath)
        #expect(DaemonControlPlanner.startAction(
            targets: [incompatible, compatible],
            explicitSocket: nil,
            defaultSocketPath: "/tmp/heimdall/daemon.sock",
            buildScopedSocketPath: "/tmp/heimdall/daemon-aaaaaaaaaaaaaaaa.sock"
        ) ==
            .useExisting(socketPath: compatible.client.socketPath))
    }

    @Test
    func `old default daemon launches current scoped manual daemon when missing`() {
        let oldDefault = Self.target(
            role: .defaultDaemon,
            socketPath: "/tmp/default.sock",
            mode: .manual,
            current: false
        )

        #expect(DaemonControlPlanner.startAction(
            targets: [oldDefault],
            explicitSocket: nil,
            defaultSocketPath: "/tmp/default.sock",
            buildScopedSocketPath: "/tmp/scoped.sock"
        ) == .launchManual(socketPath: "/tmp/scoped.sock"))
    }

    @Test
    func `clean daemon start uses canonical socket`() {
        #expect(DaemonControlPlanner.startAction(
            targets: [],
            explicitSocket: nil,
            defaultSocketPath: "/tmp/daemon.sock",
            buildScopedSocketPath: "/tmp/daemon-aaaaaaaaaaaaaaaa.sock"
        ) == .launchManual(socketPath: "/tmp/daemon.sock"))
    }

    @Test
    func `incompatible historical daemon does not block canonical launch`() {
        let historical = Self.target(
            role: .buildScopedDaemon,
            socketPath: "/tmp/daemon-bbbbbbbbbbbbbbbb.sock",
            mode: .manual,
            current: false
        )

        #expect(DaemonControlPlanner.startAction(
            targets: [historical],
            explicitSocket: nil,
            defaultSocketPath: "/tmp/daemon.sock",
            buildScopedSocketPath: "/tmp/daemon-aaaaaaaaaaaaaaaa.sock"
        ) == .launchManual(socketPath: "/tmp/daemon.sock"))
    }

    @Test
    func `historical scoped daemon does not suppress canonical legacy migration`() {
        let historical = Self.target(
            role: .buildScopedDaemon,
            socketPath: "/tmp/daemon-bbbbbbbbbbbbbbbb.sock",
            mode: .manual,
            current: false
        )
        let legacy = Self.target(
            role: .legacyDefault,
            socketPath: "/tmp/bridge.sock",
            mode: .manual,
            current: false
        )

        #expect(DaemonControlPlanner.shouldMigrateLegacyTarget(
            explicitSocket: nil,
            destinationSocketPath: "/tmp/daemon.sock",
            defaultSocketPath: "/tmp/daemon.sock",
            targets: [historical, legacy]
        ))

        let canonical = Self.target(
            role: .defaultDaemon,
            socketPath: "/tmp/daemon.sock",
            mode: .manual,
            current: false
        )
        #expect(!DaemonControlPlanner.shouldMigrateLegacyTarget(
            explicitSocket: nil,
            destinationSocketPath: "/tmp/daemon.sock",
            defaultSocketPath: "/tmp/daemon.sock",
            targets: [canonical, historical, legacy]
        ))
    }

    @Test
    func `only a current legacy daemon can replace failed migration`() {
        let oldLegacy = Self.target(
            role: .legacyDefault,
            socketPath: "/tmp/bridge.sock",
            mode: .manual,
            current: false
        )
        let currentLegacy = Self.target(
            role: .legacyDefault,
            socketPath: "/tmp/bridge.sock",
            mode: .manual,
            current: true
        )

        #expect(DaemonLaunchPolicy.compatibleLegacyFallbackSocketPath(for: oldLegacy.status) == nil)
        #expect(DaemonLaunchPolicy.compatibleLegacyFallbackSocketPath(for: currentLegacy.status) ==
            HeimdallBridgeConstants.heimdallSocketPath)
    }

    @Test
    func `incompatible current scoped daemon does not block canonical launch`() {
        let currentPath = "/tmp/daemon-aaaaaaaaaaaaaaaa.sock"
        let current = Self.target(
            role: .buildScopedDaemon,
            socketPath: currentPath,
            mode: .manual,
            current: false
        )

        #expect(DaemonControlPlanner.startAction(
            targets: [current],
            explicitSocket: nil,
            defaultSocketPath: "/tmp/daemon.sock",
            buildScopedSocketPath: currentPath
        ) == .launchManual(socketPath: "/tmp/daemon.sock"))
    }

    @Test
    func `scoped auto daemon is promoted to persistent manual`() {
        let oldDefault = Self.target(
            role: .defaultDaemon,
            socketPath: "/tmp/default.sock",
            mode: .manual,
            current: false
        )
        let scopedAuto = Self.target(
            role: .buildScopedDaemon,
            socketPath: "/tmp/scoped.sock",
            mode: .auto,
            current: true
        )

        #expect(DaemonControlPlanner.startAction(
            targets: [oldDefault, scopedAuto],
            explicitSocket: nil,
            defaultSocketPath: "/tmp/default.sock",
            buildScopedSocketPath: "/tmp/scoped.sock"
        ) ==
            .promoteAutoToManual(socketPath: "/tmp/scoped.sock", pid: 4242))
    }

    @Test
    func `scoped manual daemon is reused`() {
        let oldDefault = Self.target(
            role: .defaultDaemon,
            socketPath: "/tmp/default.sock",
            mode: .manual,
            current: false
        )
        let scopedManual = Self.target(
            role: .buildScopedDaemon,
            socketPath: "/tmp/scoped.sock",
            mode: .manual,
            current: true
        )

        #expect(DaemonControlPlanner.startAction(
            targets: [oldDefault, scopedManual],
            explicitSocket: nil,
            defaultSocketPath: "/tmp/default.sock",
            buildScopedSocketPath: "/tmp/scoped.sock"
        ) == .useExisting(socketPath: "/tmp/scoped.sock"))
    }

    @Test
    func `busy scoped auto daemon rejects promotion`() {
        let oldDefault = Self.target(
            role: .defaultDaemon,
            socketPath: "/tmp/default.sock",
            mode: .manual,
            current: false
        )
        let scopedBusy = Self.target(
            role: .buildScopedDaemon,
            socketPath: "/tmp/scoped.sock",
            mode: .auto,
            current: true,
            activeRequests: 1
        )

        #expect(DaemonControlPlanner.startAction(
            targets: [oldDefault, scopedBusy],
            explicitSocket: nil,
            defaultSocketPath: "/tmp/default.sock",
            buildScopedSocketPath: "/tmp/scoped.sock"
        ) == .rejectBusy(socketPath: "/tmp/scoped.sock"))
    }

    @Test
    func `unsafe scoped auto daemon rejects promotion`() {
        let oldDefault = Self.target(
            role: .defaultDaemon,
            socketPath: "/tmp/default.sock",
            mode: .manual,
            current: false
        )
        let scopedUnsafe = Self.target(
            role: .buildScopedDaemon,
            socketPath: "/tmp/scoped.sock",
            mode: .auto,
            current: true,
            supportsConditionalStop: false
        )

        #expect(DaemonControlPlanner.startAction(
            targets: [oldDefault, scopedUnsafe],
            explicitSocket: nil,
            defaultSocketPath: "/tmp/default.sock",
            buildScopedSocketPath: "/tmp/scoped.sock"
        ) == .rejectUnsafe(socketPath: "/tmp/scoped.sock"))
    }

    @Test
    func `explicit daemon socket remains the only control target`() {
        let explicit = Self.target(
            role: .explicit,
            socketPath: "/tmp/explicit.sock",
            mode: .manual,
            current: false
        )

        #expect(DaemonControlPlanner.startAction(
            targets: [explicit],
            explicitSocket: "/tmp/explicit.sock",
            defaultSocketPath: "/tmp/default.sock",
            buildScopedSocketPath: "/tmp/scoped.sock"
        ) == .useExisting(socketPath: "/tmp/explicit.sock"))
        #expect(DaemonControlPlanner.preferredStatusTarget(
            [explicit],
            explicitSocket: "/tmp/explicit.sock"
        )?.client.socketPath == "/tmp/explicit.sock")
    }

    private static func target(
        role: DaemonControlTargetRole,
        socketPath: String,
        mode: HeimdallDaemonMode,
        current: Bool,
        activeRequests: Int = 0,
        supportsConditionalStop: Bool = true,
        reportedSocketPath: String? = nil,
        hostKind: HeimdallBridgeHostKind = .onDemand
    ) -> DaemonControlTarget {
        let currentNames = [
            HeimdallBridgeOperation.daemonStatus.rawValue,
            HeimdallBridgeOperation.daemonStop.rawValue,
            HeimdallBridgeOperation.launchApplicationWithOptions.rawValue,
            HeimdallBridgeOperation.relaunchApplicationWithOptions.rawValue,
            HeimdallBridgeOperation.invalidateImplicitLatestSnapshot.rawValue,
        ]
        let status = HeimdallDaemonStatus(
            running: true,
            pid: 4242,
            mode: mode,
            bridge: HeimdallDaemonBridgeStatus(
                socketPath: reportedSocketPath ?? socketPath,
                hostKind: hostKind,
                allowedOperations: [.daemonStatus, .daemonStop],
                availableOperationNames: current ? currentNames : nil
            ),
            activity: HeimdallDaemonActivityStatus(
                activeRequests: activeRequests,
                lastActivityAt: nil,
                idleTimeoutSeconds: mode == .auto ? 300 : nil,
                idleExitAt: nil
            ),
            supportsConditionalStop: supportsConditionalStop
        )
        return DaemonControlTarget(
            client: DaemonControlClient(socketPath: socketPath),
            status: status,
            role: role
        )
    }
}
