// swift-tools-version: 6.2

import Foundation
import PackageDescription

let approachableConcurrencySettings: [SwiftSetting] = [
    .enableExperimentalFeature("StrictConcurrency"),
    .enableUpcomingFeature("ExistentialAny"),
    .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
]

let coreTargetSettings = approachableConcurrencySettings + [
    .unsafeFlags(["-parse-as-library"]),
]

let includeAutomationTests = ProcessInfo.processInfo.environment["HEIMDALL_INCLUDE_AUTOMATION_TESTS"] == "true"
let testTargetSettings: [SwiftSetting] = {
    var base = approachableConcurrencySettings + [.enableExperimentalFeature("SwiftTesting")]
    if includeAutomationTests {
        base.append(.define("HEIMDALL_INCLUDE_AUTOMATION_TESTS"))
    }
    return base
}()

let package = Package(
    name: "HeimdallCore",
    platforms: [
        .macOS(.v14),
    ],
    products: [
        .library(
            name: "HeimdallAutomation",
            targets: ["HeimdallAutomation"]),
        .library(
            name: "HeimdallAgentRuntime",
            targets: ["HeimdallAgentRuntime"]),
        .library(
            name: "HeimdallBridge",
            targets: ["HeimdallBridge"]),
        .library(
            name: "HeimdallCore",
            targets: ["HeimdallCore"]),
    ],
    dependencies: [
        .package(path: "../HeimdallAutomationKit"),
        .package(path: "../HeimdallFoundation"),
        .package(path: "../HeimdallProtocols"),
        .package(path: "../HeimdallExternalDependencies"),
        .package(path: "../HeimdallVisualizer"),
        .package(path: "../../Tachikoma"),
        .package(url: "https://github.com/apple/swift-configuration", from: "1.0.0"),
    ],
    targets: [
        .target(
            name: "HeimdallAutomation",
            dependencies: [
                .product(name: "HeimdallVisualizer", package: "HeimdallVisualizer"),
                .product(name: "HeimdallAutomationKit", package: "HeimdallAutomationKit"),
                .product(name: "HeimdallFoundation", package: "HeimdallFoundation"),
                .product(name: "HeimdallProtocols", package: "HeimdallProtocols"),
                .product(name: "HeimdallExternalDependencies", package: "HeimdallExternalDependencies"),
                .product(name: "Tachikoma", package: "Tachikoma"),
                .product(name: "TachikomaAudio", package: "Tachikoma"),
                .product(name: "TachikomaMCP", package: "Tachikoma"),
                .product(name: "Configuration", package: "swift-configuration"),
            ],
            path: "Sources/HeimdallAutomation",
            exclude: [
                "Services/README.md",
            ],
            swiftSettings: coreTargetSettings),
        .testTarget(
            name: "HeimdallAutomationTests",
            dependencies: [
                "HeimdallAutomation",
                "HeimdallCore",
                .product(name: "HeimdallAutomationKit", package: "HeimdallAutomationKit"),
                .product(name: "HeimdallFoundation", package: "HeimdallFoundation"),
            ],
            path: "Tests/HeimdallAutomationTests",
            swiftSettings: testTargetSettings),
        .target(
            name: "HeimdallBridge",
            dependencies: [
                .product(name: "HeimdallAutomationKit", package: "HeimdallAutomationKit"),
                .product(name: "HeimdallFoundation", package: "HeimdallFoundation"),
            ],
            path: "Sources/HeimdallBridge",
            swiftSettings: coreTargetSettings),
        .target(
            name: "HeimdallAgentRuntime",
            dependencies: [
                .target(name: "HeimdallAutomation"),
                .product(name: "HeimdallAutomationKit", package: "HeimdallAutomationKit"),
                .product(name: "HeimdallVisualizer", package: "HeimdallVisualizer"),
                .product(name: "HeimdallFoundation", package: "HeimdallFoundation"),
                .product(name: "HeimdallProtocols", package: "HeimdallProtocols"),
                .product(name: "HeimdallExternalDependencies", package: "HeimdallExternalDependencies"),
                .product(name: "Tachikoma", package: "Tachikoma"),
                .product(name: "TachikomaMCP", package: "Tachikoma"),
                .product(name: "Configuration", package: "swift-configuration"),
            ],
            path: "Sources/HeimdallAgentRuntime",
            exclude: [
                "Agent/Tools/README.md",
            ],
            swiftSettings: coreTargetSettings),
        .testTarget(
            name: "HeimdallAgentRuntimeTests",
            dependencies: [
                "HeimdallAgentRuntime",
                "HeimdallCore",
                .product(name: "HeimdallFoundation", package: "HeimdallFoundation"),
            ],
            path: "Tests/HeimdallAgentRuntimeTests",
            swiftSettings: testTargetSettings),
        .target(
            name: "HeimdallCore",
            dependencies: [
                .target(name: "HeimdallAutomation"),
                .target(name: "HeimdallAgentRuntime"),
                .target(name: "HeimdallBridge"),
                .product(name: "HeimdallVisualizer", package: "HeimdallVisualizer"),
                .product(name: "HeimdallFoundation", package: "HeimdallFoundation"),
                .product(name: "HeimdallProtocols", package: "HeimdallProtocols"),
                .product(name: "HeimdallExternalDependencies", package: "HeimdallExternalDependencies"),
                .product(name: "Tachikoma", package: "Tachikoma"),
                .product(name: "TachikomaMCP", package: "Tachikoma"),
                .product(name: "TachikomaAudio", package: "Tachikoma"),
                .product(name: "Configuration", package: "swift-configuration"),
            ],
            exclude: [
                "README.md",
            ],
            swiftSettings: coreTargetSettings),
        .testTarget(
            name: "HeimdallTests",
            dependencies: [
                "HeimdallCore",
                "HeimdallAutomation",
                "HeimdallAgentRuntime",
                .product(name: "HeimdallAutomationKit", package: "HeimdallAutomationKit"),
                .product(name: "HeimdallVisualizer", package: "HeimdallVisualizer"),
                "HeimdallFoundation",
                "HeimdallProtocols",
            ],
            resources: [
                .process("Resources"),
            ],
            swiftSettings: testTargetSettings),
    ],
    swiftLanguageModes: [.v6])
