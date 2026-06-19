// swift-tools-version: 6.2
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let approachableConcurrencySettings: [SwiftSetting] = [
    .enableExperimentalFeature("StrictConcurrency"),
    .enableUpcomingFeature("ExistentialAny"),
    .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
    .defaultIsolation(MainActor.self),
]

let package = Package(
    name: "Heimdall",
    platforms: [
        .macOS(.v14),
    ],
    products: [
        .library(
            name: "Heimdall",
            targets: ["Heimdall"]),
    ],
    dependencies: [
        .package(path: "../../Core/HeimdallCore"),
        .package(path: "../../Core/HeimdallUICore"),
        .package(path: "../../Tachikoma"),
        .package(url: "https://github.com/sindresorhus/KeyboardShortcuts", from: "2.0.0"),
        .package(url: "https://github.com/sparkle-project/Sparkle", from: "2.8.1"),
    ],
    targets: [
        .target(
            name: "Heimdall",
            dependencies: [
                .product(name: "HeimdallCore", package: "HeimdallCore"),
                .product(name: "HeimdallUICore", package: "HeimdallUICore"),
                .product(name: "Tachikoma", package: "Tachikoma"),
                .product(name: "TachikomaAudio", package: "Tachikoma"),
                .product(name: "KeyboardShortcuts", package: "KeyboardShortcuts"),
                .product(name: "Sparkle", package: "Sparkle"),
            ],
            path: "Heimdall",
            exclude: ["HeimdallApp.swift", "Info.plist", "Heimdall.entitlements", "Features/StatusBar/README.md"],
            resources: [
                .process("Assets.xcassets"),
            ],
            swiftSettings: approachableConcurrencySettings),
        .testTarget(
            name: "HeimdallTests",
            dependencies: ["Heimdall"],
            path: "HeimdallTests",
            exclude: ["README.md"],
            swiftSettings: approachableConcurrencySettings),
    ],
    swiftLanguageModes: [.v6])
