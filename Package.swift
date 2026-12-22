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
        .binaryTarget(name: "VisioMoveEssential3", url: "https://my-develop.staging-2022.visioglobe.com/sdks/VisioMoveEssential3-iOS-3.0.0-20261222.xcframework.zip", checksum: "b1edf170e3f3cbd0bd214e7cdb41a7cdc9808e47780194ad6380a870b2b157fa"),
        // END BINARY TARGET
    ]
)
