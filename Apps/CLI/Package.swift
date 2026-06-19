// swift-tools-version: 6.2
import Foundation
import PackageDescription

let packageDirectory = URL(fileURLWithPath: #filePath).deletingLastPathComponent()
let infoPlistPath = ProcessInfo.processInfo.environment["HEIMDALL_CLI_INFO_PLIST_PATH"] ??
    packageDirectory.appendingPathComponent("Sources/Resources/Info.plist").path

let concurrencyBaseSettings: [SwiftSetting] = [
    .enableExperimentalFeature("StrictConcurrency"),
    .enableUpcomingFeature("ExistentialAny"),
    .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
    .enableExperimentalFeature("RetroactiveConformances"),
]

let cliConcurrencySettings = concurrencyBaseSettings + [
    .defaultIsolation(MainActor.self),
]

let swiftTestingSettings = cliConcurrencySettings + [
    .enableExperimentalFeature("SwiftTesting"),
]

let includeAutomationTests = ProcessInfo.processInfo.environment["HEIMDALL_INCLUDE_AUTOMATION_TESTS"] == "true"

var targets: [Target] = [
        .target(
            name: "HeimdallCLI",
            dependencies: [
            .product(name: "Commander", package: "Commander"),
            .product(name: "MCP", package: "swift-sdk"),
            .product(name: "Spinner", package: "Spinner"),
            .product(name: "TauTUI", package: "TauTUI"),
            .product(name: "HeimdallCore", package: "HeimdallCore"),
            .product(name: "HeimdallBridge", package: "HeimdallCore"),
            .product(name: "HeimdallVisualizer", package: "HeimdallVisualizer"),
            .product(name: "Tachikoma", package: "Tachikoma"),
            .product(name: "TachikomaMCP", package: "Tachikoma"),
            .product(name: "Swiftdansi", package: "Swiftdansi"),
            ],
            path: "Sources/HeimdallCLI",
            swiftSettings: cliConcurrencySettings),
        .executableTarget(
        name: "heimdall",
        dependencies: [
            "HeimdallCLI",
        ],
        path: "Sources/HeimdallExec",
        swiftSettings: cliConcurrencySettings,
        linkerSettings: [
            .unsafeFlags([
                "-Xlinker", "-sectcreate",
                "-Xlinker", "__TEXT",
                "-Xlinker", "__info_plist",
                "-Xlinker", infoPlistPath,
                // Ensure LC_UUID is generated for macOS 26 compatibility
                "-Xlinker", "-random_uuid",
            ]),
        ]),
    .testTarget(
        name: "CoreCLITests",
        dependencies: [
            "HeimdallCLI",
            .product(name: "HeimdallFoundation", package: "HeimdallFoundation"),
            .product(name: "HeimdallAutomation", package: "HeimdallCore"),
            .product(name: "HeimdallAgentRuntime", package: "HeimdallCore"),
            .product(name: "HeimdallCore", package: "HeimdallCore"),
        ],
        path: "Tests/CoreCLITests",
        swiftSettings: swiftTestingSettings),
    .testTarget(
        name: "CLIRuntimeTests",
        dependencies: [
            "HeimdallCLI",
            .product(name: "HeimdallFoundation", package: "HeimdallFoundation"),
            .product(name: "Subprocess", package: "swift-subprocess"),
        ],
        path: "Tests/CLIRuntimeTests",
        swiftSettings: swiftTestingSettings),
]

if includeAutomationTests {
    targets.append(
        .testTarget(
            name: "CLIAutomationTests",
            dependencies: [
                "HeimdallCLI",
                .product(name: "HeimdallFoundation", package: "HeimdallFoundation"),
                .product(name: "HeimdallCore", package: "HeimdallCore"),
                .product(name: "HeimdallAgentRuntime", package: "HeimdallCore"),
                .product(name: "HeimdallAutomation", package: "HeimdallCore"),
                .product(name: "Subprocess", package: "swift-subprocess"),
            ],
            path: "Tests/CLIAutomationTests",
            resources: [
                .process("__snapshots__"),
            ],
            swiftSettings: swiftTestingSettings)
    )
}



let package = Package(
    name: "heimdall",
    platforms: [
        .macOS(.v15),
    ],
    products: [
        .executable(
            name: "heimdall",
            targets: ["heimdall"]),
    ],
    dependencies: [
        .package(path: "../../Commander"),
        .package(url: "https://github.com/modelcontextprotocol/swift-sdk.git", "0.12.0" ..< "0.13.0"),
        .package(url: "https://github.com/dominicegginton/Spinner", from: "2.1.0"),
        .package(url: "https://github.com/swiftlang/swift-subprocess.git", from: "0.2.1"),
        .package(path: "../../TauTUI"),
        .package(path: "../../Core/HeimdallFoundation"),
        .package(path: "../../Core/HeimdallVisualizer"),
        .package(path: "../../Core/HeimdallCore"),
        .package(path: "../../Tachikoma"),
        .package(path: "../../Swiftdansi"),
    ],
    targets: targets,
    swiftLanguageModes: [.v6])
