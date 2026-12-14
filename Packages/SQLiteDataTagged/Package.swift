// swift-tools-version: 6.1

import PackageDescription

let package = Package(
    name: "SQLiteDataTagged",
    platforms: [
        .macOS(.v14),
    ],
    products: [
        .library(
            name: "SQLiteDataTagged",
            targets: ["SQLiteDataTagged"]
        ),
    ],
    dependencies: [
        .package(
            url: "https://github.com/pointfreeco/sqlite-data",
            "1.11.0"..<"1.12.0",
            traits: ["Tagged"]
        ),
        .package(
            url: "https://github.com/pointfreeco/swift-tagged",
            from: "0.10.0"
        ),
    ],
    targets: [
        .target(
            name: "SQLiteDataTagged",
            dependencies: [
                .product(name: "SQLiteData", package: "sqlite-data"),
                .product(name: "Tagged", package: "swift-tagged"),
            ]
        ),
    ]
)
