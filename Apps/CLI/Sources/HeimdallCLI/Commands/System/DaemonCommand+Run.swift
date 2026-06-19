import Commander
import Foundation
import HeimdallBridge
import HeimdallCore

extension DaemonCommand {
    @MainActor
    struct Run: AsyncRuntimeCommand, CommanderBindableCommand, RuntimeOptionsConfigurable {
        nonisolated(unsafe) static var commandDescription: CommandDescription {
            MainActorCommandDescription.describe {
                CommandDescription(
                    commandName: "run",
                    abstract: "Run the daemon (internal)"
                )
            }
        }

        @Option(name: .long, help: "Daemon mode (manual, auto)")
        var mode: String = "manual"

        @Option(name: .long, help: "Override bridge socket path")
        var bridgeSocket: String?

        @Option(name: .long, help: "Window tracker poll interval in milliseconds (default 1000)")
        var pollIntervalMs: Int?

        @Option(name: .long, help: "Idle seconds before auto daemon shutdown")
        var idleTimeoutSeconds: Double?

        @RuntimeStorage private var runtime: CommandRuntime?
        var runtimeOptions = CommandRuntimeOptions()

        mutating func run(using runtime: CommandRuntime) async throws {
            self.runtime = runtime
            let pollInterval = TimeInterval(Double(self.pollIntervalMs ?? 1000) / 1000.0)
            let config = try Self.configuration(
                mode: self.mode,
                bridgeSocket: self.bridgeSocket,
                pollInterval: pollInterval,
                idleTimeoutSeconds: self.idleTimeoutSeconds
            )

            let daemon = HeimdallDaemon(configuration: config)
            try await daemon.runUntilStopChecked()
        }

        static func configuration(
            mode: String,
            bridgeSocket: String?,
            pollInterval: TimeInterval,
            idleTimeoutSeconds: Double?
        ) throws -> HeimdallDaemon.Configuration {
            let normalizedMode = mode.lowercased()
            if normalizedMode == "mcp" {
                throw ValidationError(
                    "Standalone MCP daemon mode is unavailable; use `heimdall mcp` so the MCP transport owns its lifecycle."
                )
            }
            return if normalizedMode == "auto" {
                .auto(
                    bridgeSocketPath: bridgeSocket ?? HeimdallBridgeConstants.daemonSocketPath,
                    windowPollInterval: pollInterval,
                    idleTimeout: idleTimeoutSeconds ?? CommandRuntime.defaultDaemonIdleTimeoutSeconds
                )
            } else {
                .manual(
                    bridgeSocketPath: bridgeSocket ?? HeimdallBridgeConstants.daemonSocketPath,
                    windowPollInterval: pollInterval
                )
            }
        }

        mutating func applyCommanderValues(_ values: CommanderBindableValues) throws {
            if let modeOption = values.singleOption("mode") {
                self.mode = modeOption
            }
            if let socketOption = values.singleOption("bridge-socket") {
                self.bridgeSocket = socketOption
            }
            if let pollMs = try values.decodeOption("pollIntervalMs", as: Int.self) {
                self.pollIntervalMs = pollMs
            }
            if let idleSeconds = try values.decodeOption("idleTimeoutSeconds", as: Double.self) {
                self.idleTimeoutSeconds = idleSeconds
            }
        }
    }
}
