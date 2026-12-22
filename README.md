# VisioMoveEssential3

VisioMoveEssential3 displays Visioglobe indoor maps in 3D with RealityKit, on iOS, macOS and visionOS.

## Requirements

| Platform | Minimum version |
| --- | --- |
| iOS / iPadOS | 26.0 |
| macOS | 26.0 |
| visionOS | 26.0 |

Xcode 26 or later is required.

## Installation

### Swift Package Manager

In Xcode, choose **File > Add Package Dependencies…**, then either:

- enter `https://github.com/visioglobe-sas/VisioMoveEssential3-SPM` with the dependency rule
  **Up to Next Major Version** from `3.0.0`, or
- click **Add Local…** and select this directory (the one that contains `Package.swift`).

Add the `VisioMoveEssential3` library to your app target.

In a `Package.swift` manifest:

```swift
dependencies: [
    .package(url: "https://github.com/visioglobe-sas/VisioMoveEssential3-SPM", from: "3.0.0"),
],
targets: [
    .target(name: "MyApp", dependencies: [
        .product(name: "VisioMoveEssential3", package: "VisioMoveEssential3-SPM"),
    ]),
]
```

The package downloads the SDK binary (XCFramework) from Visioglobe's servers when it's resolved.

## Quick start

```swift
import SwiftUI
import VisioMoveEssential3

struct MapScreen: View {
    @State private var sdk = VisioMoveEssential3()
    @State private var view: VMES3View?

    var body: some View {
        ZStack {
            if let view {
                VMES3MapView(view: view)
            }
        }
        .task {
            guard let options = VMES3LoadOptions(bundleNamed: "MyVenue.bundle") else { return }
            let venue = try? await sdk.loadVenue(options)
            if let venue {
                view = try? await sdk.createView(venue: venue)
            }
        }
    }
}
```

## Examples

A ready-to-run example app (iOS, macOS, visionOS), with a demo venue and a catalog of small, independent demos
(camera, routing, position tracking, dynamic content, search, events, appearance, localization…), is available at:

https://my-develop.staging-2022.visioglobe.com/sdks/VisioMoveEssential-iOS-V3-Examples.zip

Unzip it, open `VisioMoveEssential3Examples.xcodeproj`, select your development team, then build and run:
Xcode downloads this package automatically.

## Documentation

The full API reference and articles are delivered as a DocC archive alongside this package.
