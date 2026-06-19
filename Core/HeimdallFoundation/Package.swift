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

let package = Package(
    name: "HeimdallFoundation",
    platforms: [
        .macOS(.v14),
    ],
    products: [
        .library(
            name: "HeimdallFoundation",
            targets: ["HeimdallFoundation"]),
    ],
    dependencies: [],
    targets: [
        .target(
            name: "HeimdallFoundation",
            dependencies: [],
            swiftSettings: foundationTargetSettings),
        .testTarget(
            name: "HeimdallFoundationTests",
            dependencies: ["HeimdallFoundation"],
            swiftSettings: approachableConcurrencySettings),
    ],
    swiftLanguageModes: [.v6])
