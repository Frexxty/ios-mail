// swift-tools-version: 5.9

import PackageDescription

// Local stand-in for Proton's private ProtonUIFoundations package (gitlab.protontech.ch).
// It provides only the API that this repository uses.
let package = Package(
    name: "ProtonUIFoundations",
    platforms: [.iOS(.v17)],
    products: [
        .library(name: "ProtonUIFoundations", targets: ["ProtonUIFoundations"])
    ],
    dependencies: [
        .package(path: "../../Modules/InboxDesignSystem"),
        .package(url: "https://github.com/apple/swift-collections.git", exact: "1.3.0"),
    ],
    targets: [
        .target(
            name: "ProtonUIFoundations",
            dependencies: [
                .product(name: "InboxDesignSystem", package: "InboxDesignSystem"),
                .product(name: "OrderedCollections", package: "swift-collections"),
            ]
        )
    ]
)
