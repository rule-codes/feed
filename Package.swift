// swift-tools-version: 6.4

import PackageDescription

let package = Package(
    name: "feed",
    platforms: [
        .macOS(.v27),
        .iOS(.v27),
        .tvOS(.v27),
        .watchOS(.v27),
        .visionOS(.v27),
    ],
    products: [
        .library(name: "Feed", targets: ["Feed"]),
        .library(name: "Feed SQL", targets: ["Feed SQL"]),
        .library(name: "Feed Schema", targets: ["Feed Schema"]),
        .library(name: "Feed Store", targets: ["Feed Store"]),
        .library(name: "Feed API", targets: ["Feed API"]),
        .library(name: "Feed View", targets: ["Feed View"]),
        .library(name: "Feed HTML", targets: ["Feed HTML"]),
        .library(name: "Feed Git", targets: ["Feed Git"]),
        .library(name: "Feed Test Support", targets: ["Feed Test Support"]),
    ],
    traits: [
        .trait(name: "Git", description: "Feed Git: a repository is a Feed.Source, over Git.Hosting, and takes git")
    ],
    dependencies: [
        .package(url: "https://github.com/rule-codes/git", branch: "main"),
        .package(url: "https://github.com/rule-codes/interface", branch: "main"),
        .package(url: "https://github.com/rule-codes/json", branch: "main", traits: ["Macros", "Time", "IETF_RFC_3986", "Tagged"]),
        .package(url: "https://github.com/rule-codes/tagged", branch: "main"),
        .package(url: "https://github.com/rule-codes/time", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-3986", branch: "main"),
        .package(url: "https://github.com/rule-codes/sql", branch: "main", traits: ["Interface", "Tagged"]),
        .package(url: "https://github.com/rule-codes/iso-9075-3", branch: "main", traits: ["Interface"]),
        .package(url: "https://github.com/rule-codes/sqlite", branch: "main", traits: ["SQL"]),
        .package(url: "https://github.com/rule-codes/file-system", branch: "main"),
        .package(url: "https://github.com/rule-codes/http", branch: "main"),
        .package(url: "https://github.com/rule-codes/http-router", branch: "main", traits: ["Either", "Interface", "JSON"]),
        .package(url: "https://github.com/rule-codes/ietf-rfc-9110", branch: "main"),
        .package(url: "https://github.com/rule-codes/ietf-rfc-3339", branch: "main"),
        .package(url: "https://github.com/rule-codes/html", branch: "main"),
        .package(url: "https://github.com/rule-codes/source", branch: "main"),
        .package(url: "https://github.com/rule-codes/product", branch: "main", traits: ["Macro"]),
        .package(url: "https://github.com/rule-codes/optic", branch: "main"),
        .package(url: "https://github.com/rule-codes/standard-library-extensions", branch: "main"),
    ],
    targets: [
        .target(
            name: "Feed",
            dependencies: [
                .product(name: "Interface", package: "interface"),
                .product(name: "JSON", package: "json"),
                .product(name: "JSON Macros", package: "json"),
                .product(name: "JSON Time", package: "json"),
                .product(name: "JSON IETF RFC 3986", package: "json"),
                .product(name: "JSON Tagged", package: "json"),
                .product(name: "Tagged", package: "tagged"),
                .product(name: "Time", package: "time"),
                .product(name: "IETF RFC 3986", package: "ietf-rfc-3986"),
                .product(name: "Product Macro", package: "product"),
            ]
        ),
        .target(
            name: "Feed SQL",
            dependencies: [
                .target(name: "Feed"),
                .product(name: "SQL", package: "sql"),
                .product(name: "SQL Macros", package: "sql"),
                .product(name: "Optic", package: "optic"),
                .product(name: "IETF RFC 3986", package: "ietf-rfc-3986"),
            ]
        ),
        .target(
            name: "Feed Schema",
            dependencies: [
                .target(name: "Feed"),
                .product(name: "SQL", package: "sql"),
                .product(name: "SQL Macros", package: "sql"),
                .product(name: "SQL Migrations", package: "sql"),
                .product(name: "ISO 9075-3", package: "iso-9075-3"),
            ],
            exclude: ["Migrations.lock"]
        ),
        .target(
            name: "Feed Store",
            dependencies: [
                .target(name: "Feed"),
                .target(name: "Feed SQL"),
                .product(name: "SQL", package: "sql"),
                .product(name: "SQL Interface", package: "sql"),
                .product(name: "ISO 9075-3", package: "iso-9075-3"),
            ]
        ),
        .target(
            name: "Feed API",
            dependencies: [
                .target(name: "Feed"),
                .product(name: "HTTP", package: "http"),
                .product(name: "HTTP Router", package: "http-router"),
                .product(name: "HTTP Router Interface", package: "http-router"),
                .product(name: "HTTP Router JSON", package: "http-router"),
                .product(name: "IETF RFC 9110", package: "ietf-rfc-9110"),
            ]
        ),
        .target(
            name: "Feed View",
            dependencies: [
                .target(name: "Feed"),
                .product(name: "Product Macro", package: "product"),
            ]
        ),
        .target(
            name: "Feed HTML",
            dependencies: [
                .target(name: "Feed"),
                .target(name: "Feed View"),
                .product(name: "HTML", package: "html"),
                .product(name: "IETF RFC 3339", package: "ietf-rfc-3339"),
            ]
        ),
        .target(
            name: "Feed Git",
            dependencies: [
                .target(name: "Feed"),
                .product(name: "Git", package: "git", condition: .when(traits: ["Git"])),
                .product(name: "Git Hosting", package: "git", condition: .when(traits: ["Git"])),
            ]
        ),
        .target(
            name: "Feed Test Support",
            dependencies: [
                .target(name: "Feed"),
                .product(name: "SQL Test Support", package: "sql"),
            ]
        ),
        .testTarget(
            name: "Feed Git Tests",
            dependencies: [
                .target(name: "Feed"),
                .target(name: "Feed Git"),
                .product(name: "Git", package: "git", condition: .when(traits: ["Git"])),
                .product(name: "Git Hosting", package: "git", condition: .when(traits: ["Git"])),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions", condition: .when(traits: ["Git"])),
            ]
        ),
        .testTarget(
            name: "Feed Schema Tests",
            dependencies: [
                .target(name: "Feed"),
                .target(name: "Feed Schema"),
                .product(name: "SQL", package: "sql"),
                .product(name: "SQL Migrations", package: "sql"),
                .product(name: "SQL Test Support", package: "sql"),
                .product(name: "File System", package: "file-system"),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions"),
            ]
        ),
        .testTarget(
            name: "Feed Store Tests",
            dependencies: [
                .target(name: "Feed"),
                .target(name: "Feed SQL"),
                .target(name: "Feed Schema"),
                .target(name: "Feed Store"),
                .target(name: "Feed Test Support"),
                .product(name: "Interface", package: "interface"),
                .product(name: "ISO 9075-3", package: "iso-9075-3"),
                .product(name: "SQL", package: "sql"),
                .product(name: "SQL Macros", package: "sql"),
                .product(name: "Source", package: "source"),
                .product(name: "SQLite", package: "sqlite"),
                .product(name: "SQLite SQL", package: "sqlite"),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions"),
            ]
        ),
        .testTarget(
            name: "Feed API Tests",
            dependencies: [
                .target(name: "Feed"),
                .target(name: "Feed API"),
                .target(name: "Feed Schema"),
                .target(name: "Feed Store"),
                .target(name: "Feed Test Support"),
                .product(name: "HTTP", package: "http"),
                .product(name: "HTTP Router", package: "http-router"),
                .product(name: "HTTP Router Interface", package: "http-router"),
                .product(name: "SQLite", package: "sqlite"),
                .product(name: "SQLite SQL", package: "sqlite"),
                .product(name: "Standard Library Extensions Test Support", package: "standard-library-extensions"),
            ]
        ),
        .testTarget(
            name: "Feed View Tests",
            dependencies: [
                .target(name: "Feed"),
                .target(name: "Feed View"),
                .target(name: "Feed Test Support"),
            ]
        ),
        .testTarget(
            name: "Feed HTML Tests",
            dependencies: [
                .target(name: "Feed"),
                .target(name: "Feed View"),
                .target(name: "Feed HTML"),
                .target(name: "Feed Test Support"),
                .product(name: "HTML", package: "html"),
                .product(name: "Time", package: "time"),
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
