// swift-tools-version: 6.2
import PackageDescription

let approachableConcurrencySettings: [SwiftSetting] = [
    .enableExperimentalFeature("StrictConcurrency"),
    .enableUpcomingFeature("ExistentialAny"),
    .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
    .defaultIsolation(MainActor.self),
]

let package = Package(
    name: "HeimdallUICore",
    platforms: [.macOS(.v14)],
    products: [
        .library(
            name: "HeimdallUICore",
            targets: ["HeimdallUICore"]),
    ],
    dependencies: [
        .package(path: "../HeimdallCore"),
        .package(path: "../../AXorcist"),
    ],
    targets: [
        .target(
            name: "HeimdallUICore",
            dependencies: [
                .product(name: "HeimdallCore", package: "HeimdallCore"),
                .product(name: "AXorcist", package: "AXorcist"),
            ],
            swiftSettings: approachableConcurrencySettings),
        .testTarget(
            name: "HeimdallUITests",
            dependencies: ["HeimdallUICore"],
            swiftSettings: approachableConcurrencySettings),
    ])
