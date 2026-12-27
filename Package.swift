// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "unicode-normalization",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Unicode Normalization", targets: ["Unicode Normalization"])
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/unicode-ucd", branch: "main")
    ],
    targets: [
        .target(
            name: "Unicode Normalization",
            dependencies: [
                .product(name: "Unicode UCD", package: "unicode-ucd")
            ]
        ),
        .testTarget(
            name: "Unicode Normalization Tests",
            dependencies: [
                .target(name: "Unicode Normalization")
            ],
            exclude: ["Fixtures"]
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
