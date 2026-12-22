// swift-tools-version: 5.9

import PackageDescription

// Local stand-in for Proton's private ProtonCoreET package (et-protoncore). It has a plain sign-in screen that
// drives the public Rust SDK's LoginFlow, Proton's human verification page in a sheet, and an account sheet with
// sign-out. Password change, security keys and QR sign-in show "not available in this build" screens.
//
// AccountLogin depends on ProtonUIFoundations without using it: the real package re-exports it that way,
// and InboxCoreUI, InboxContacts, InboxRSVP and the app import ProtonUIFoundations through AccountLogin.
// AccountLogin also depends on AccountChallenge because TestableShareExtension imports AccountChallenge
// while only reaching this package through InboxCoreUI -> AccountLogin.
let package = Package(
    name: "ProtonCoreET",
    platforms: [.iOS(.v17)],
    products: [
        .library(name: "AccountChallenge", targets: ["AccountChallenge"]),
        .library(name: "AccountLogin", targets: ["AccountLogin"]),
        .library(name: "AccountManager", targets: ["AccountManager"]),
        .library(name: "AccountPassword", targets: ["AccountPassword"]),
        .library(name: "ProtonCoreUtilities", targets: ["ProtonCoreUtilities"]),
    ],
    dependencies: [
        .package(path: "../../ProtonPackages/proton_app_uniffi"),
        .package(path: "../../Modules/InboxDesignSystem"),
        .package(path: "../ProtonUIFoundations"),
    ],
    targets: [
        .target(
            name: "ProtonCoreUtilities"
        ),
        .target(
            name: "AccountChallenge",
            dependencies: [
                "ProtonCoreUtilities",
                .product(name: "proton_app_uniffi", package: "proton_app_uniffi"),
            ]
        ),
        .target(
            name: "AccountLogin",
            dependencies: [
                "AccountChallenge",
                "ProtonCoreUtilities",
                .product(name: "InboxDesignSystem", package: "InboxDesignSystem"),
                .product(name: "ProtonUIFoundations", package: "ProtonUIFoundations"),
                .product(name: "proton_app_uniffi", package: "proton_app_uniffi"),
            ]
        ),
        .target(
            name: "AccountManager",
            dependencies: [
                "AccountLogin",
                "ProtonCoreUtilities",
                .product(name: "InboxDesignSystem", package: "InboxDesignSystem"),
                .product(name: "proton_app_uniffi", package: "proton_app_uniffi"),
            ]
        ),
        .target(
            name: "AccountPassword",
            dependencies: [
                "AccountLogin",
                "ProtonCoreUtilities",
                .product(name: "InboxDesignSystem", package: "InboxDesignSystem"),
                .product(name: "proton_app_uniffi", package: "proton_app_uniffi"),
            ]
        ),
    ]
)
