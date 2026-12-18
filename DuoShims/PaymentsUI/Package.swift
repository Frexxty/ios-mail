// swift-tools-version: 5.9

import PackageDescription

// Local stand-in for Proton's private PaymentsUI package. Its only screen says that subscriptions
// aren't available in this build.
let package = Package(
    name: "PaymentsUI",
    platforms: [.iOS(.v17)],
    products: [
        .library(name: "PaymentsUI", targets: ["PaymentsUI"])
    ],
    dependencies: [
        .package(path: "../PaymentsNG"),
        .package(path: "../../ProtonPackages/proton_app_uniffi"),
    ],
    targets: [
        .target(
            name: "PaymentsUI",
            dependencies: [
                .product(name: "PaymentsNG", package: "PaymentsNG"),
                .product(name: "proton_app_uniffi", package: "proton_app_uniffi"),
            ]
        )
    ]
)
