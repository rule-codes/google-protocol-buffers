// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "google-protocol-buffers",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Google Protocol Buffers", targets: ["Google Protocol Buffers"])
    ],
    dependencies: [
        .package(
            url: "https://github.com/rule-codes/binary",
            branch: "main",
            traits: ["LEB128"]
        ),
        .package(url: "https://github.com/rule-codes/byte", branch: "main"),
        .package(url: "https://github.com/rule-codes/google", branch: "main"),
    ],
    targets: [
        .target(
            name: "Google Protocol Buffers",
            dependencies: [
                .product(name: "Binary", package: "binary"),
                .product(name: "Byte", package: "byte"),
                .product(name: "Google", package: "google"),
            ]
        ),
        .testTarget(
            name: "Google Protocol Buffers Tests",
            dependencies: [
                .target(name: "Google Protocol Buffers")
            ]
        ),
    ],
    swiftLanguageModes: [.v6]
)

for target in package.targets where ![.system, .binary, .plugin, .macro].contains(target.type) {
    target.swiftSettings =
        (target.swiftSettings ?? []) + [
            .strictMemorySafety(),
            .enableUpcomingFeature("ExistentialAny"),
            .enableUpcomingFeature("InternalImportsByDefault"),
            .enableUpcomingFeature("MemberImportVisibility"),
            .enableUpcomingFeature("NonisolatedNonsendingByDefault"),
            .enableUpcomingFeature("InferIsolatedConformances"),
            .enableExperimentalFeature("Lifetimes"),
            .treatAllWarnings(as: .error),
        ]
}
