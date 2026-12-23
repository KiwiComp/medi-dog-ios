// swift-tools-version: 6.2

import PackageDescription

// The same upcoming features as the app target (approachable concurrency and member import
// visibility), so that async code behaves the same in the package and in the app.
let swiftSettings: [SwiftSetting] = [
    .enableUpcomingFeature("InferIsolatedConformances"),
    .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
    .enableUpcomingFeature("MemberImportVisibility"),
]

// macOS is listed so that the tests can run on a Mac without a simulator, as in CI.
let package = Package(
    name: "AppCore",
    platforms: [.iOS(.v17), .macOS(.v14)],
    products: [
        .library(name: "AppDomain", targets: ["AppDomain"]),
        .library(name: "AppData", targets: ["AppData"]),
    ],
    targets: [
        .target(name: "AppDomain", swiftSettings: swiftSettings),
        .target(name: "AppData", dependencies: ["AppDomain"], swiftSettings: swiftSettings),
        .testTarget(
            name: "AppDomainTests",
            dependencies: ["AppDomain"],
            swiftSettings: swiftSettings
        ),
        .testTarget(
            name: "AppDataTests",
            dependencies: ["AppData", "AppDomain"],
            swiftSettings: swiftSettings
        ),
    ],
    swiftLanguageModes: [.v6]
)
