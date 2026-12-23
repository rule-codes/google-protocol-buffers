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
        .library(name: "Google Protocol Buffers", targets: ["Google Protocol Buffers"]),
        .library(name: "Google Protocol Buffers JSON", targets: ["Google Protocol Buffers JSON"]),
    ],
    dependencies: [
        .package(
            url: "https://github.com/rule-codes/binary",
            branch: "main",
            traits: ["LEB128"]
        ),
        .package(url: "https://github.com/rule-codes/byte", branch: "main"),
        .package(url: "https://github.com/rule-codes/calendar", branch: "main", traits: ["Gregorian"]),
        .package(url: "https://github.com/rule-codes/cardinal", branch: "main"),
        .package(url: "https://github.com/rule-codes/google", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-3339", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-4648", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-8259", branch: "main"),
        .package(url: "https://github.com/rule-codes/time", branch: "main"),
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
        .target(
            name: "Google Protocol Buffers JSON",
            dependencies: [
                .target(name: "Google Protocol Buffers"),
                .product(name: "Calendar", package: "calendar"),
                .product(name: "Calendar Gregorian", package: "calendar"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "IETF RFC 3339", package: "ietf-rfc-3339"),
                .product(name: "IETF RFC 4648", package: "ietf-rfc-4648"),
                .product(name: "IETF RFC 8259", package: "ietf-rfc-8259"),
                .product(name: "Time", package: "time"),
            ]
        ),
        .testTarget(
            name: "Google Protocol Buffers Tests",
            dependencies: [
                .target(name: "Google Protocol Buffers")
            ]
        ),
        .testTarget(
            name: "Google Protocol Buffers JSON Tests",
            dependencies: [
                .target(name: "Google Protocol Buffers JSON")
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
