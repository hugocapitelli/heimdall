// swift-tools-version: 6.2

import PackageDescription

let approachableConcurrencySettings: [SwiftSetting] = [
    .enableExperimentalFeature("StrictConcurrency"),
    .enableExperimentalFeature("SwiftTesting"),
    .enableUpcomingFeature("ExistentialAny"),
    .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
]

let kitTargetSettings = approachableConcurrencySettings + [
    .unsafeFlags(["-parse-as-library"]),
]

let package = Package(
    name: "HeimdallAutomationKit",
    platforms: [
        .macOS(.v14),
    ],
    products: [
        .library(
            name: "HeimdallAutomationKit",
            targets: ["HeimdallAutomationKit"]),
    ],
    dependencies: [
        .package(path: "../HeimdallFoundation"),
        .package(path: "../HeimdallProtocols"),
        .package(path: "../../AXorcist"),
        .package(url: "https://github.com/apple/swift-algorithms", from: "1.2.1"),
    ],
    targets: [
        .target(
            name: "HeimdallAutomationKit",
            dependencies: [
                .product(name: "HeimdallFoundation", package: "HeimdallFoundation"),
                .product(name: "HeimdallProtocols", package: "HeimdallProtocols"),
                .product(name: "AXorcist", package: "AXorcist"),
                .product(name: "Algorithms", package: "swift-algorithms"),
            ],
            exclude: ["Core/README.md"],
            swiftSettings: kitTargetSettings),
        .testTarget(
            name: "HeimdallAutomationKitTests",
            dependencies: ["HeimdallAutomationKit"],
            path: "Tests/HeimdallAutomationKitTests",
            swiftSettings: approachableConcurrencySettings),
    ],
    swiftLanguageModes: [.v6])
