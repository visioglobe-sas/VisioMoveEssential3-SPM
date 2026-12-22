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

- enter the URL of the VisioMoveEssential3 package repository, or
- click **Add Local…** and select this directory (the one that contains `Package.swift`).

Add the `VisioMoveEssential3` library to your app target.

In a `Package.swift` manifest:

```swift
dependencies: [
    .package(url: "<VisioMoveEssential3 package repository URL>", from: "3.0.0"),
],
targets: [
    .target(name: "MyApp", dependencies: [
        .product(name: "VisioMoveEssential3", package: "VisioMoveEssential3"),
    ]),
]
```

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

`Examples/VisioMoveEssential3Examples` is a multiplatform app (iOS, macOS, visionOS) that uses this package.
It's a catalog of small, independent demos, each in its own file under `Demos/`:

| Demo | Shows |
| --- | --- |
| Basic map | Loading a venue and displaying it with the built-in interface |
| Camera | `goToGlobal`, `goToBuilding`, `goToFloor`, `goToPOI`, `goTo(_:)`, chained animations |
| Routing | Single and multi-destination routes, trace style, SwiftUI route markers, step-by-step instructions |
| Position tracking | A simulated walk along a route, tracking modes, leaving the route |
| Dynamic content | Surface colors, images, labels, lines, SwiftUI markers, and foreign markers |
| Custom search | Your own search interface, built from the venue's data model |
| Events | Observable view properties and the `events()` sequence |
| Appearance | Colors, color scheme, and the parts of the built-in interface |
| Localization | Switching languages, and overriding the SDK's strings from the app |
| Lifecycle | Loading and unloading a venue, and displaying it in several views |
| Published map | Downloading a map from the Visioglobe map server by its hash |
| Augmented reality | Rendering the venue on a real surface (iOS) |

Open `Examples/VisioMoveEssential3Examples/VisioMoveEssential3Examples.xcodeproj`, select your development
team, then build and run.

## Documentation

The full API reference and articles are delivered as a DocC archive alongside this package.
