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
        .library(name: "Google Protocol Buffers Form", targets: ["Google Protocol Buffers Form"]),
        .library(name: "Google Protocol Buffers Text Format", targets: ["Google Protocol Buffers Text Format"]),
        .library(name: "Google Protocol Buffers Test Support", targets: ["Google Protocol Buffers Test Support"]),
    ],
    traits: [
        .trait(name: "JSON", description: "Google.ProtocolBuffers.Duration and .FieldMask as JSON strings, over json"),
        .trait(name: "Form", description: "Google Protocol Buffers Form: Duration and FieldMask as form values, over form"),
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/ascii", branch: "main"),
        .package(
            url: "https://github.com/rule-codes/binary",
            branch: "main",
            traits: ["LEB128"]
        ),
        .package(url: "https://github.com/rule-codes/byte", branch: "main"),
        .package(url: "https://github.com/rule-codes/calendar", branch: "main", traits: ["Gregorian"]),
        .package(url: "https://github.com/rule-codes/cardinal", branch: "main"),
        .package(url: "https://github.com/rule-codes/coder", branch: "main", traits: ["Map"]),
        .package(url: "https://github.com/rule-codes/form", branch: "main"),
        .package(url: "https://github.com/rule-codes/google-publications", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-3339", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-4648", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-8259", branch: "main"),
        .package(url: "https://github.com/rule-codes/json", branch: "main"),
        .package(url: "https://github.com/rule-codes/text", branch: "main", traits: ["Byte"]),
        .package(url: "https://github.com/rule-codes/time", branch: "main"),
        .package(url: "https://github.com/rule-codes/product", branch: "main", traits: ["Macro"]),
    ],
    targets: [
        .target(
            name: "Google Protocol Buffers",
            dependencies: [
                .product(name: "ASCII", package: "ascii"),
                .product(name: "Binary", package: "binary"),
                .product(name: "Byte", package: "byte"),
                .product(name: "Google", package: "google-publications"),
            ]
        ),
        .target(
            name: "Google Protocol Buffers JSON",
            dependencies: [
                .product(name: "Product Macro", package: "product"),
                .target(name: "Google Protocol Buffers"),
                .product(name: "ASCII", package: "ascii"),
                .product(name: "Calendar", package: "calendar"),
                .product(name: "Calendar Gregorian", package: "calendar"),
                .product(name: "Cardinal", package: "cardinal"),
                .product(name: "Coder", package: "coder", condition: .when(traits: ["JSON"])),
                .product(name: "JSON", package: "json", condition: .when(traits: ["JSON"])),
                .product(name: "IETF RFC 3339", package: "ietf-rfc-3339"),
                .product(name: "IETF RFC 4648", package: "ietf-rfc-4648"),
                .product(name: "IETF RFC 8259", package: "ietf-rfc-8259"),
                .product(name: "Time", package: "time"),
            ]
        ),
        .target(
            name: "Google Protocol Buffers Form",
            dependencies: [
                .target(name: "Google Protocol Buffers"),
                .target(name: "Google Protocol Buffers JSON"),
                .product(name: "Coder", package: "coder", condition: .when(traits: ["Form"])),
                .product(name: "Form", package: "form", condition: .when(traits: ["Form"])),
            ]
        ),
        .target(
            name: "Google Protocol Buffers Text Format",
            dependencies: [
                .target(name: "Google Protocol Buffers"),
                .product(name: "ASCII", package: "ascii"),
                .product(name: "Byte", package: "byte"),
                .product(name: "Text", package: "text"),
            ]
        ),
        .target(
            name: "Google Protocol Buffers Test Support",
            dependencies: [
                .target(name: "Google Protocol Buffers")
            ],
            path: "Tests/Support"
        ),
        .testTarget(
            name: "Google Protocol Buffers Tests",
            dependencies: [
                .target(name: "Google Protocol Buffers"),
                .target(name: "Google Protocol Buffers Test Support"),
                .target(name: "Google Protocol Buffers Text Format"),
                .product(name: "Text", package: "text"),
            ]
        ),
        .testTarget(
            name: "Google Protocol Buffers JSON Tests",
            dependencies: [
                .target(name: "Google Protocol Buffers JSON"),
                .product(name: "Coder", package: "coder", condition: .when(traits: ["JSON"])),
                .product(name: "JSON", package: "json", condition: .when(traits: ["JSON"])),
            ]
        ),
        .testTarget(
            name: "Google Protocol Buffers Form Tests",
            dependencies: [
                .target(name: "Google Protocol Buffers Form"),
                .product(name: "Coder", package: "coder", condition: .when(traits: ["Form"])),
                .product(name: "Form", package: "form", condition: .when(traits: ["Form"])),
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
