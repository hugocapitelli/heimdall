// swift-tools-version: 6.2

import PackageDescription

let approachableConcurrencySettings: [SwiftSetting] = [
    .enableExperimentalFeature("StrictConcurrency"),
    .enableUpcomingFeature("ExistentialAny"),
    .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
]

let visualizerTargetSettings = approachableConcurrencySettings + [
    .unsafeFlags(["-parse-as-library"]),
]

let testTargetSettings: [SwiftSetting] = approachableConcurrencySettings + [
    .enableExperimentalFeature("SwiftTesting"),
]

let package = Package(
    name: "HeimdallVisualizer",
    platforms: [
        .macOS(.v14),
    ],
    products: [
        .library(
            name: "HeimdallVisualizer",
            targets: ["HeimdallVisualizer"]),
    ],
    dependencies: [
        .package(path: "../HeimdallFoundation"),
        .package(path: "../HeimdallProtocols"),
        .package(url: "https://github.com/apple/swift-algorithms", from: "1.2.1"),
    ],
    targets: [
        .target(
            name: "HeimdallVisualizer",
            dependencies: [
                .product(name: "HeimdallFoundation", package: "HeimdallFoundation"),
                .product(name: "HeimdallProtocols", package: "HeimdallProtocols"),
                .product(name: "Algorithms", package: "swift-algorithms"),
            ],
            swiftSettings: visualizerTargetSettings),
        .testTarget(
            name: "HeimdallVisualizerTests",
            dependencies: [
                "HeimdallVisualizer",
                .product(name: "HeimdallFoundation", package: "HeimdallFoundation"),
                .product(name: "HeimdallProtocols", package: "HeimdallProtocols"),
            ],
            swiftSettings: testTargetSettings),
    ],
    swiftLanguageModes: [.v6])
