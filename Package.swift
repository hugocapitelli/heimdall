// swift-tools-version: 6.2

import PackageDescription

let approachableConcurrencySettings: [SwiftSetting] = [
    .enableExperimentalFeature("StrictConcurrency"),
    .enableUpcomingFeature("ExistentialAny"),
    .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
]

let foundationTargetSettings = approachableConcurrencySettings + [
    .unsafeFlags(["-parse-as-library"]),
]

let protocolTargetSettings = approachableConcurrencySettings + [
    .defaultIsolation(MainActor.self),
    .unsafeFlags([
        "-Xfrontend", "-warn-long-function-bodies=50",
        "-Xfrontend", "-warn-long-expression-type-checking=50",
    ], .when(configuration: .debug)),
]

let kitTargetSettings = approachableConcurrencySettings + [
    .enableExperimentalFeature("SwiftTesting"),
    .unsafeFlags(["-parse-as-library"]),
]

let coreTargetSettings = approachableConcurrencySettings + [
    .unsafeFlags(["-parse-as-library"]),
]

let package = Package(
    name: "Heimdall",
    platforms: [
        .macOS(.v14),
    ],
    products: [
        .library(
            name: "HeimdallFoundation",
            targets: ["HeimdallFoundation"]),
        .library(
            name: "HeimdallProtocols",
            targets: ["HeimdallProtocols"]),
        .library(
            name: "HeimdallAutomationKit",
            targets: ["HeimdallAutomationKit"]),
        .library(
            name: "HeimdallBridge",
            targets: ["HeimdallBridge"]),
    ],
    dependencies: [
        .package(url: "https://github.com/steipete/AXorcist.git", exact: "0.1.2"),
        .package(url: "https://github.com/apple/swift-algorithms", from: "1.2.1"),
    ],
    targets: [
        .target(
            name: "HeimdallFoundation",
            dependencies: [],
            path: "Core/HeimdallFoundation/Sources/HeimdallFoundation",
            swiftSettings: foundationTargetSettings),
        .target(
            name: "HeimdallProtocols",
            dependencies: [
                "HeimdallFoundation",
            ],
            path: "Core/HeimdallProtocols/Sources/HeimdallProtocols",
            swiftSettings: protocolTargetSettings),
        .target(
            name: "HeimdallAutomationKit",
            dependencies: [
                "HeimdallFoundation",
                "HeimdallProtocols",
                .product(name: "AXorcist", package: "AXorcist"),
                .product(name: "Algorithms", package: "swift-algorithms"),
            ],
            path: "Core/HeimdallAutomationKit/Sources/HeimdallAutomationKit",
            exclude: ["Core/README.md"],
            swiftSettings: kitTargetSettings),
        .target(
            name: "HeimdallBridge",
            dependencies: [
                "HeimdallAutomationKit",
                "HeimdallFoundation",
            ],
            path: "Core/HeimdallCore/Sources/HeimdallBridge",
            swiftSettings: coreTargetSettings),
    ],
    swiftLanguageModes: [.v6])
