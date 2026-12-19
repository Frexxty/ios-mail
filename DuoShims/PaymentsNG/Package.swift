// swift-tools-version: 5.9

import PackageDescription

// Local stand-in for Proton's private PaymentsNG package (et-protoncore). It has the plan models the
// upsell UI reads and stubbed managers that never talk to StoreKit or the network.
let package = Package(
    name: "PaymentsNG",
    platforms: [.iOS(.v17)],
    products: [
        .library(name: "PaymentsNG", targets: ["PaymentsNG"])
    ],
    dependencies: [
        .package(path: "../../ProtonPackages/proton_app_uniffi")
    ],
    targets: [
        .target(
            name: "PaymentsNG",
            dependencies: [
                .product(name: "proton_app_uniffi", package: "proton_app_uniffi")
            ]
        )
    ]
)
