// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "testing",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    dependencies: [
        .package(name: "feed", path: ".."),
        .package(url: "https://github.com/rule-codes/sql", branch: "main"),
        .package(url: "https://github.com/rule-codes/postgresql", branch: "main", traits: ["Socket"]),
        .package(url: "https://github.com/rule-codes/standard-library-extensions", branch: "main"),
    ],
    targets: [
        .testTarget(
            name: "Feed Store PostgreSQL Tests",
            dependencies: [
                .product(name: "Feed", package: "feed"),
                .product(name: "Feed SQL", package: "feed"),
                .product(name: "Feed Schema", package: "feed"),
                .product(name: "Feed Store", package: "feed"),
                .product(name: "Feed Test Support", package: "feed"),
                .product(name: "SQL", package: "sql"),
                .product(name: "PostgreSQL", package: "postgresql"),
                .product(name: "PostgreSQL SQL", package: "postgresql"),
                .product(name: "PostgreSQL Test Support", package: "postgresql"),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions"),
            ],
            path: "Feed Store PostgreSQL Tests"
        )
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
