//
//  Demo.swift
//  VisioMoveEssential3Examples
//
//  Copyright (c) Visioglobe SAS. All rights reserved.
//

import SwiftUI

/// The demos available in the catalog.
enum Demo: String, CaseIterable, Identifiable, Hashable {
    case basic
    case camera
    case routing
    case positionTracking
    case dynamicContent
    case search
    case events
    case appearance
    case localization
    case lifecycle
    case publishedMap
    #if os(iOS)
    case augmentedReality
    #endif

    var id: Self { self }

    var title: String {
        switch self {
        case .basic: "Basic map"
        case .camera: "Camera"
        case .routing: "Routing"
        case .positionTracking: "Position tracking"
        case .dynamicContent: "Dynamic content"
        case .search: "Custom search"
        case .events: "Events"
        case .appearance: "Appearance"
        case .localization: "Localization"
        case .lifecycle: "Lifecycle"
        case .publishedMap: "Published map"
        #if os(iOS)
        case .augmentedReality: "Augmented reality"
        #endif
        }
    }

    var systemImage: String {
        switch self {
        case .basic: "map"
        case .camera: "camera.viewfinder"
        case .routing: "point.topleft.down.to.point.bottomright.curvepath"
        case .positionTracking: "location"
        case .dynamicContent: "square.on.square.badge.person.crop"
        case .search: "magnifyingglass"
        case .events: "bolt.horizontal"
        case .appearance: "paintpalette"
        case .localization: "globe"
        case .lifecycle: "arrow.triangle.2.circlepath"
        case .publishedMap: "icloud.and.arrow.down"
        #if os(iOS)
        case .augmentedReality: "arkit"
        #endif
        }
    }

    var summary: String {
        switch self {
        case .basic: "Load a venue and display it with the built-in interface."
        case .camera: "Move the camera to the venue, a building, a floor, or a POI."
        case .routing: "Compute a route, customize its trace, and follow it step by step."
        case .positionTracking: "Simulate a user walking along a route."
        case .dynamicContent: "Highlight surfaces and add images, labels, lines, and SwiftUI markers."
        case .search: "Replace the built-in search with your own SwiftUI interface."
        case .events: "Observe taps, selection, floor changes, and navigation events."
        case .appearance: "Change colors, color scheme, and the parts of the built-in interface."
        case .localization: "Switch the language of the venue content and route instructions."
        case .lifecycle: "Load and unload a venue, and display it in several views."
        case .publishedMap: "Download a map published on the Visioglobe map server."
        #if os(iOS)
        case .augmentedReality: "Place the venue on a real surface around you."
        #endif
        }
    }

    @MainActor @ViewBuilder
    var destination: some View {
        switch self {
        case .basic: BasicDemo()
        case .camera: CameraDemo()
        case .routing: RoutingDemo()
        case .positionTracking: PositionTrackingDemo()
        case .dynamicContent: DynamicContentDemo()
        case .search: SearchDemo()
        case .events: EventsDemo()
        case .appearance: AppearanceDemo()
        case .localization: LocalizationDemo()
        case .lifecycle: LifecycleDemo()
        case .publishedMap: PublishedMapDemo()
        #if os(iOS)
        case .augmentedReality: AugmentedRealityDemo()
        #endif
        }
    }
}
