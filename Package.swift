// swift-tools-version: 6.2
//
// VisioMoveEssential3
// Copyright (c) Visioglobe SAS. All rights reserved.
//
// Delivered Swift package: the SDK ships as a binary XCFramework.
// Scripts/build_swift_package.sh copies this directory into build/ and, when
// VME3_BINARY_URL is set, replaces the local binary target with a remote one.

import PackageDescription

let package = Package(
    name: "VisioMoveEssential3",
    platforms: [
        .iOS(.v26),
        .macOS(.v26),
        .visionOS(.v26),
    ],
    products: [
        .library(name: "VisioMoveEssential3", targets: ["VisioMoveEssential3"]),
    ],
    targets: [
        // BEGIN BINARY TARGET
        .binaryTarget(name: "VisioMoveEssential3", url: "https://my-develop.staging-2022.visioglobe.com/sdks/VisioMoveEssential3-iOS-3.0.0-20261222.xcframework.zip", checksum: "1ffb3211d0dbb2a7a7b7533dc28b6fa4e8418e20321525e0953e1dbb86a4fbc9"),
        // END BINARY TARGET
    ]
)
