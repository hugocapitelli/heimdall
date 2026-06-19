//
//  CommandRuntime.swift
//  HeimdallCLI
//

import Darwin
import Foundation
import HeimdallAutomation
import HeimdallAutomationKit
import HeimdallBridge
import HeimdallCore
import HeimdallFoundation
import HeimdallProtocols

/// Shared options that control logging and output behavior.
struct CommandRuntimeOptions {
    var verbose = false
    var jsonOutput = false
    var logLevel: LogLevel?
    var captureEnginePreference: String?
    var inputStrategy: UIInputStrategy?
    var preferRemote = true
    var remoteIsolationRequested = false
    var autoStartDaemon = true
    var bridgeSocketPath: String?
    var requiresElementActions = false
    var requiresInspectAccessibilityTree = false
    var requiresBrowserMCP = false
    var requiresApplicationLaunchOptions = false
    var requiresApplicationRelaunch = false
    var requiresSurvivingApplicationHost = false
    var requiresHostApplicationInventory = false
    var requiresImplicitSnapshotInvalidation = false
    var requiresCallerDesktopMutationBarrier = false
    var usesPerToolSnapshotInvalidation = false
    var requiresExactWindowTargetedClicks = false
    var requiresPostEventClickPermission = false

    func makeConfiguration() -> CommandRuntime.Configuration {
        CommandRuntime.Configuration(
            verbose: self.verbose,
            jsonOutput: self.jsonOutput,
            logLevel: self.logLevel,
            captureEnginePreference: self.captureEnginePreference,
            inputStrategy: self.inputStrategy
        )
    }

    func applyingEnvironmentOverrides(environment: [String: String]) -> CommandRuntimeOptions {
        var options = self
        if options.captureEnginePreference == nil,
           let captureEngine = Self.captureEnginePreference(environment: environment) {
            options.captureEnginePreference = captureEngine
            if !options.requiresApplicationLaunchOptions && !options.requiresHostApplicationInventory {
                options.preferRemote = false
            }
        }
        return options
    }

    static func captureEnginePreference(environment: [String: String]) -> String? {
        guard let value = environment["HEIMDALL_CAPTURE_ENGINE"]?
            .trimmingCharacters(in: .whitespacesAndNewlines),
            !value.isEmpty else {
            return nil
        }
        return value
    }
}

/// Runtime context passed to runtime-aware commands.
struct CommandRuntime {
    static let defaultDaemonIdleTimeoutSeconds: TimeInterval = 300

    @TaskLocal
    private static var serviceOverride: HeimdallServices?

    struct Configuration {
        var verbose: Bool
        var jsonOutput: Bool
        var logLevel: LogLevel?
        var captureEnginePreference: String?
        var inputStrategy: UIInputStrategy?
    }

    let configuration: Configuration
    let hostDescription: String
    let selectedRemoteSocketPath: String?
    let selectedRemoteHostProcessIdentifier: pid_t?
    let snapshotInvalidationRemoteSocketPaths: [String]
    let applicationRelaunchAllowed: Bool
    let interactionMutationTracker: InteractionMutationTracker
    @MainActor let services: any HeimdallServiceProviding
    @MainActor let logger: Logger

    @MainActor
    var observationTimeoutMutationTracker: InteractionMutationTracker? {
        if self.selectedRemoteSocketPath == nil || self.interactionMutationTracker.hasPendingDurableMutation {
            return self.interactionMutationTracker
        }
        return nil
    }

    @MainActor
    init(
        configuration: Configuration,
        services: any HeimdallServiceProviding,
        hostDescription: String = "local (in-process)",
        selectedRemoteSocketPath: String? = nil,
        selectedRemoteHostProcessIdentifier: pid_t? = nil,
        snapshotInvalidationRemoteSocketPaths: [String] = [],
        applicationRelaunchAllowed: Bool = true,
        interactionMutationTracker: InteractionMutationTracker = InteractionMutationTracker()
    ) {
        // Keep Tachikoma credential/profile resolution aligned with Heimdall CLI storage.
        HeimdallCore.ConfigurationManager.configureTachikomaProfileDirectory()

        self.configuration = configuration
        self.services = services
        self.hostDescription = hostDescription
        self.selectedRemoteSocketPath = selectedRemoteSocketPath
        self.selectedRemoteHostProcessIdentifier = selectedRemoteHostProcessIdentifier
        self.snapshotInvalidationRemoteSocketPaths = snapshotInvalidationRemoteSocketPaths
        self.applicationRelaunchAllowed = applicationRelaunchAllowed
        self.interactionMutationTracker = interactionMutationTracker
        self.logger = Logger.shared

        services.installAgentRuntimeDefaults()

        self.logger.setJsonOutputMode(configuration.jsonOutput)
        let explicitLevel = configuration.logLevel
        var shouldEnableVerbose = configuration.verbose
        if configuration.jsonOutput && explicitLevel == nil {
            shouldEnableVerbose = true
        }
        if let explicitLevel, explicitLevel <= .verbose {
            shouldEnableVerbose = true
        }

        self.logger.setVerboseMode(shouldEnableVerbose)

        if let explicitLevel {
            self.logger.setMinimumLogLevel(explicitLevel)
        } else if shouldEnableVerbose {
            self.logger.setMinimumLogLevel(.verbose)
        } else {
            self.logger.resetMinimumLogLevel()
        }

        let visualizerConsoleLevel: HeimdallProtocols.LogLevel? = if let explicitLevel {
            explicitLevel.coreLogLevel
        } else if shouldEnableVerbose {
            .debug
        } else {
            nil
        }

        VisualizationClient.shared.setConsoleLogLevelOverride(visualizerConsoleLevel)
        VisualizationClient.shared.setConsoleMirroringEnabled(configuration.verbose)

        self.services.ensureVisualizerConnection()

        self.logger.debug("Runtime host: \(hostDescription)")
    }

    @MainActor
    init(options: CommandRuntimeOptions, services: any HeimdallServiceProviding) {
        self.init(configuration: options.makeConfiguration(), services: services)
    }
}

extension CommandRuntime {
    @MainActor
    static func makeDefault(options: CommandRuntimeOptions) -> CommandRuntime {
        let effectiveOptions = options.applyingEnvironmentOverrides(environment: ProcessInfo.processInfo.environment)
        let services = self.serviceOverride ?? self.makeLocalServices(options: effectiveOptions)
        return CommandRuntime(configuration: effectiveOptions.makeConfiguration(), services: services)
    }

    @MainActor
    static func makeDefault() -> CommandRuntime {
        self.makeDefault(options: CommandRuntimeOptions())
    }

    @MainActor
    static func makeDefaultAsync(options: CommandRuntimeOptions) async -> CommandRuntime {
        let effectiveOptions = options.applyingEnvironmentOverrides(environment: ProcessInfo.processInfo.environment)
        if let override = serviceOverride {
            return CommandRuntime(options: effectiveOptions, services: override)
        }

        let resolution = await resolveServices(options: effectiveOptions)
        return CommandRuntime(
            configuration: effectiveOptions.makeConfiguration(),
            services: resolution.services,
            hostDescription: resolution.hostDescription,
            selectedRemoteSocketPath: resolution.selectedRemoteSocketPath,
            selectedRemoteHostProcessIdentifier: resolution.selectedRemoteHostProcessIdentifier,
            snapshotInvalidationRemoteSocketPaths: resolution.snapshotInvalidationRemoteSocketPaths,
            applicationRelaunchAllowed: resolution.applicationRelaunchAllowed
        )
    }

    @MainActor
    static func makeDefaultAsync() async -> CommandRuntime {
        await self.makeDefaultAsync(options: CommandRuntimeOptions())
    }

    @MainActor
    static func withInjectedServices<T>(
        _ services: HeimdallServices,
        perform operation: () async throws -> T
    ) async rethrows -> T {
        try await self.$serviceOverride.withValue(services) {
            try await operation()
        }
    }

    @MainActor
    private static func resolveServices(options: CommandRuntimeOptions) async -> RuntimeHostResolver.Resolution {
        await RuntimeHostResolver.resolveServices(options: options)
    }

    static func explicitBridgeSocket(
        options: CommandRuntimeOptions,
        environment: [String: String]
    ) -> String? {
        BridgeSocketResolver.explicitBridgeSocket(options: options, environment: environment)
    }

    static func shouldAutoStartDaemon(
        options: CommandRuntimeOptions,
        environment: [String: String]
    ) -> Bool {
        DaemonLaunchPolicy.shouldAutoStartDaemon(options: options, environment: environment)
    }

    static func daemonSocketPath(environment: [String: String]) -> String {
        DaemonLaunchPolicy.daemonSocketPath(environment: environment)
    }

    static func daemonIdleTimeoutSeconds(environment: [String: String]) -> TimeInterval {
        DaemonLaunchPolicy.daemonIdleTimeoutSeconds(environment: environment)
    }

    static func onDemandDaemonArguments(socketPath: String, idleTimeoutSeconds: TimeInterval) -> [String] {
        DaemonLaunchPolicy.onDemandDaemonArguments(socketPath: socketPath, idleTimeoutSeconds: idleTimeoutSeconds)
    }

    @MainActor
    private static func makeLocalServices(options: CommandRuntimeOptions) -> HeimdallServices {
        RuntimeServiceFactory.makeLocalServices(options: options)
    }

    static func hasInputStrategyEnvironmentOverride(environment: [String: String]) -> Bool {
        RuntimeInputPolicyResolver.hasEnvironmentOverride(environment: environment)
    }

    static func hasInputStrategyConfigOverride(input: HeimdallAutomation.Configuration.InputConfig?) -> Bool {
        RuntimeInputPolicyResolver.hasConfigOverride(input: input)
    }

    static func supportsRemoteRequirements(
        for handshake: HeimdallBridgeHandshakeResponse,
        options: CommandRuntimeOptions
    ) -> Bool {
        BridgeCapabilityPolicy.supportsRemoteRequirements(for: handshake, options: options)
    }

    static func supportsTargetedHotkeys(for handshake: HeimdallBridgeHandshakeResponse) -> Bool {
        BridgeCapabilityPolicy.supportsTargetedHotkeys(for: handshake)
    }

    static func supportsTargetedTypeActions(for handshake: HeimdallBridgeHandshakeResponse) -> Bool {
        BridgeCapabilityPolicy.supportsTargetedTypeActions(for: handshake)
    }

    static func supportsTargetedClicks(for handshake: HeimdallBridgeHandshakeResponse) -> Bool {
        BridgeCapabilityPolicy.supportsTargetedClicks(for: handshake)
    }

    static func supportsApplicationLaunchOptions(for handshake: HeimdallBridgeHandshakeResponse) -> Bool {
        BridgeCapabilityPolicy.supportsApplicationLaunchOptions(for: handshake)
    }

    static func supportsApplicationRelaunch(for handshake: HeimdallBridgeHandshakeResponse) -> Bool {
        BridgeCapabilityPolicy.supportsApplicationRelaunch(for: handshake)
    }

    static func supportsImplicitSnapshotInvalidation(for handshake: HeimdallBridgeHandshakeResponse) -> Bool {
        BridgeCapabilityPolicy.supportsImplicitSnapshotInvalidation(for: handshake)
    }

    static func supportsElementActions(for handshake: HeimdallBridgeHandshakeResponse) -> Bool {
        BridgeCapabilityPolicy.supportsElementActions(for: handshake)
    }

    static func supportsDesktopObservation(for handshake: HeimdallBridgeHandshakeResponse) -> Bool {
        BridgeCapabilityPolicy.supportsDesktopObservation(for: handshake)
    }

    static func supportsInspectAccessibilityTree(for handshake: HeimdallBridgeHandshakeResponse) -> Bool {
        BridgeCapabilityPolicy.supportsInspectAccessibilityTree(for: handshake)
    }

    static func supportsBrowserMCP(for handshake: HeimdallBridgeHandshakeResponse) -> Bool {
        BridgeCapabilityPolicy.supportsBrowserMCP(for: handshake)
    }

    static func supportsPostEventPermissionRequest(for handshake: HeimdallBridgeHandshakeResponse) -> Bool {
        BridgeCapabilityPolicy.supportsPostEventPermissionRequest(for: handshake)
    }

    static func targetedHotkeyAvailability(for handshake: HeimdallBridgeHandshakeResponse)
    -> (isEnabled: Bool, unavailableReason: String?, missingPermissions: Set<HeimdallBridgePermissionKind>) {
        BridgeCapabilityPolicy.targetedHotkeyAvailability(for: handshake)
    }

    static func targetedTypeAvailability(for handshake: HeimdallBridgeHandshakeResponse)
    -> (isEnabled: Bool, unavailableReason: String?, missingPermissions: Set<HeimdallBridgePermissionKind>) {
        BridgeCapabilityPolicy.targetedTypeAvailability(for: handshake)
    }

    static func targetedClickAvailability(for handshake: HeimdallBridgeHandshakeResponse)
    -> (isEnabled: Bool, unavailableReason: String?, missingPermissions: Set<HeimdallBridgePermissionKind>) {
        BridgeCapabilityPolicy.targetedClickAvailability(for: handshake)
    }
}

/// Commands that need access to verbose/json flags even before a runtime is injected
/// (e.g., during unit tests) can conform to this protocol and store the parsed options.
protocol RuntimeOptionsConfigurable {
    var runtimeOptions: CommandRuntimeOptions { get set }
}

extension RuntimeOptionsConfigurable {
    mutating func setRuntimeOptions(_ options: CommandRuntimeOptions) {
        runtimeOptions = options
    }
}

@propertyWrapper
struct RuntimeStorage<Value: ExpressibleByNilLiteral> {
    private var storage: Value

    init() {
        self.storage = nil
    }

    var wrappedValue: Value {
        get { self.storage }
        set { self.storage = newValue }
    }
}

extension RuntimeStorage: Codable where Value: ExpressibleByNilLiteral {
    init(from _: any Decoder) throws {
        self.storage = nil
    }

    func encode(to _: any Encoder) throws {}
}

extension RuntimeStorage: Sendable where Value: Sendable {}

extension LogLevel {
    fileprivate var coreLogLevel: HeimdallProtocols.LogLevel {
        switch self {
        case .trace: .trace
        case .verbose: .debug
        case .debug: .debug
        case .info: .info
        case .warning: .warning
        case .error: .error
        case .critical: .critical
        }
    }
}
