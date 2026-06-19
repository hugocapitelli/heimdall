// swift-tools-version: 6.2

import PackageDescription

let approachableConcurrencySettings: [SwiftSetting] = [
    .enableExperimentalFeature("StrictConcurrency"),
    .enableUpcomingFeature("ExistentialAny"),
    .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
    .defaultIsolation(MainActor.self),
]

let protocolTargetSettings = approachableConcurrencySettings + [
    .unsafeFlags([
        "-Xfrontend", "-warn-long-function-bodies=50",
        "-Xfrontend", "-warn-long-expression-type-checking=50",
    ], .when(configuration: .debug)),
]

let package = Package(
    name: "HeimdallProtocols",
    platforms: [
        .macOS(.v14),
    ],
    products: [
        .library(
            name: "HeimdallProtocols",
            targets: ["HeimdallProtocols"]),
    ],
    dependencies: [
        .package(path: "../HeimdallFoundation"),
    ],
    targets: [
        .target(
            name: "HeimdallProtocols",
            dependencies: [
                "HeimdallFoundation",
            ],
            swiftSettings: protocolTargetSettings),
        .testTarget(
            name: "HeimdallProtocolsTests",
            dependencies: ["HeimdallProtocols"],
            swiftSettings: approachableConcurrencySettings),
    ],
    swiftLanguageModes: [.v6])
