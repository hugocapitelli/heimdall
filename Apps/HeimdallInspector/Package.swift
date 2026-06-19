// swift-tools-version: 6.2
import PackageDescription

let approachableConcurrencySettings: [SwiftSetting] = [
    .enableExperimentalFeature("StrictConcurrency"),
    .enableUpcomingFeature("ExistentialAny"),
    .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
    .defaultIsolation(MainActor.self),
]

let package = Package(
    name: "HeimdallInspector",
    platforms: [.macOS(.v14)],
    products: [
        .executable(
            name: "HeimdallInspector",
            targets: ["HeimdallInspector"]),
    ],
    dependencies: [
        .package(path: "../../AXorcist"),
        .package(path: "../../Core/HeimdallCore"),
        .package(path: "../../Core/HeimdallUICore"),
    ],
    targets: [
        .executableTarget(
            name: "HeimdallInspector",
            dependencies: [
                .product(name: "AXorcist", package: "AXorcist"),
                .product(name: "HeimdallCore", package: "HeimdallCore"),
                .product(name: "HeimdallUICore", package: "HeimdallUICore"),
            ],
            path: "Inspector",
            exclude: ["Info.plist", "HeimdallInspector.entitlements", "AppIcon.icon-source"],
            resources: [
                .process("Assets.xcassets"),
            ],
            swiftSettings: approachableConcurrencySettings),
        .testTarget(
            name: "HeimdallInspectorTests",
            dependencies: ["HeimdallInspector"],
            path: "Tests/HeimdallInspectorTests",
            swiftSettings: approachableConcurrencySettings),
    ])
