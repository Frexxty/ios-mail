// swift-tools-version: 5.9
// The swift-tools-version declares the minimum version of Swift required to build this package.

import PackageDescription

let package = Package(
    name: "InboxCore",
    defaultLocalization: "en",
    platforms: [.iOS(.v17)],
    products: [
        .library(name: "InboxCore", targets: ["InboxCore"])
    ],
    dependencies: [
        .package(path: "../../ProtonPackages/proton_app_uniffi"),
        .package(path: "../TryCatch"),
        // iphone-duo fork: Xcode 27.3 can't compile the module interface of Sentry 8.54.0 to 8.58.4 for app extensions.
        .package(url: "https://github.com/getsentry/sentry-cocoa", "8.8.0"..<"8.54.0"),
    ],
    targets: [
        .target(
            name: "InboxCore",
            dependencies: [
                "proton_app_uniffi",
                "TryCatch",
                .product(name: "Sentry", package: "sentry-cocoa"),
            ],
            resources: [
                .process("Resources")
            ]
        ),
        .testTarget(
            name: "InboxCoreTests",
            dependencies: [
                .target(name: "InboxCore")
            ]
        ),
    ]
)
