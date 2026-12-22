//
//  BasicDemo.swift
//  VisioMoveEssential3Examples
//
//  Copyright (c) Visioglobe SAS. All rights reserved.
//

import SwiftUI
import VisioMoveEssential3

/// The minimal integration: load the venue, create its view, and display it.
///
/// The built-in interface (floor selector, search, POI details, route planner…) comes for free.
/// See `DemoMapScreen` for the loading code, which fits in a few lines:
///
/// ```swift
/// let venue = try await sdk.loadVenue(VMES3LoadOptions(bundleNamed: "VisioIsland.bundle")!)
/// let view = try await sdk.createView(venue: venue)
/// // SwiftUI: VMES3MapView(view: view)
/// ```
struct BasicDemo: View {
    var body: some View {
        DemoMapScreen(demo: .basic)
    }
}
