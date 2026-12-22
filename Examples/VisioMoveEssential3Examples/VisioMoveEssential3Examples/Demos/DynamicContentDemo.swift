//
//  DynamicContentDemo.swift
//  VisioMoveEssential3Examples
//
//  Copyright (c) Visioglobe SAS. All rights reserved.
//

import SwiftUI
import VisioMoveEssential3

/// Dynamic content: everything you add hangs on a POI that you create with `createPOI(id:floor:categories:)`.
///
/// Elements are classes: change their properties and every view of the venue updates.
struct DynamicContentDemo: View {
    var body: some View {
        DemoMapScreen(demo: .dynamicContent) { view in
            ContentOptions(view: view)
        } overlay: { view in
            ForeignMarkersOverlay(view: view)
        }
    }
}

private struct ContentOptions: View {
    let view: VMES3View

    @State private var highlightedCategory: VMES3Category?
    @State private var highlightColor = Color.orange
    @State private var highlighted: [VMES3Surface] = []
    @State private var dynamicPOI: VMES3POI?
    @State private var label: VMES3Label?
    @State private var labelText = "Welcome!"
    @State private var labelVisible = true

    private var venue: VMES3Venue { view.venue }

    var body: some View {
        Form {
            Section {
                Picker("Category", selection: $highlightedCategory) {
                    Text("None").tag(VMES3Category?.none)
                    ForEach(venue.categories) { category in
                        Text(category.name).tag(VMES3Category?.some(category))
                    }
                }
                ColorPicker("Color", selection: $highlightColor)
            } header: {
                Text("Highlight surfaces")
            } footer: {
                Text("Sets `topColor` on the surfaces of the POIs of a category; `nil` restores the original color.")
            }
            .onChange(of: highlightedCategory) { highlight() }
            .onChange(of: highlightColor) { highlight() }

            Section {
                if dynamicPOI == nil {
                    Button("Add content near the office entrance", systemImage: "plus.square.on.square") {
                        addContent()
                    }
                } else {
                    Button("Remove the content", systemImage: "trash", role: .destructive) {
                        removeContent()
                    }
                }
            } header: {
                Text("Add content")
            } footer: {
                Text("Adds a 3D image, a text label, an animated line, a SwiftUI marker, and a foreign marker drawn by the app.")
            }

            if let label {
                Section("Modify the label") {
                    TextField("Text", text: $labelText)
                        .onChange(of: labelText) { _, text in label.text = text }
                    Toggle("Visible", isOn: $labelVisible)
                        .onChange(of: labelVisible) { _, visible in label.isVisible = visible }
                }
            }
        }
    }

    private func highlight() {
        for surface in highlighted {
            surface.topColor = nil
        }
        highlighted = venue.pois
            .filter { poi in poi.categories.contains { $0 === highlightedCategory } }
            .flatMap(\.surfaces)
        for surface in highlighted {
            surface.topColor = highlightColor
        }
    }

    private func addContent() {
        guard let anchor = venue.poi(id: VisioIsland.POI.officeEntrance),
              let floor = anchor.floor,
              let center = venue.center(of: anchor) else { return }
        do {
            let poi = try venue.createPOI(id: "examples.dynamic-content", floor: floor)

            // A 3D image, facing the camera. Here an icon of the venue bundle; any local file URL works.
            try venue.createImage(for: poi, at: center.offset(north: 12), url: venue.baseURL.appending(path: "icons/info.png"),
                                  width: 5)

            // A text label, created with the color of the app.
            label = try venue.createLabel(for: poi, at: center.offset(north: 20), text: labelText, width: 24,
                                          color: .accentColor)
            labelVisible = true

            // An animated line around the entrance.
            let loop = [center.offset(north: -8, east: -8), center.offset(north: -8, east: 8),
                        center.offset(north: 8, east: 8), center.offset(north: 8, east: -8),
                        center.offset(north: -8, east: -8)]
            try venue.createLine(for: poi, positions: loop, thickness: 1.2, color: .orange, displayMode: .progress,
                                 animationSpeed: 40)

            // A SwiftUI view anchored on the map: the SDK draws it and keeps it in place.
            try venue.createMarker(for: poi, at: center) {
                Label("Office entrance", systemImage: "door.left.hand.open")
                    .font(.caption.bold())
                    .padding(.horizontal, 10)
                    .padding(.vertical, 6)
                    .background(.orange, in: .capsule)
                    .foregroundStyle(.white)
            }

            // A foreign marker: the SDK only publishes its screen position (see `ForeignMarkersOverlay`).
            try venue.createForeignMarker(for: poi, at: center.offset(north: -20))

            dynamicPOI = poi
            view.goToPOI(anchor, animation: VMES3AnimationOptions(pitch: 50))
        } catch {
            print("Cannot add the content: \(error.localizedDescription)")
        }
    }

    private func removeContent() {
        // Removing the POI removes all of its elements.
        if let dynamicPOI { venue.removePOI(dynamicPOI) }
        dynamicPOI = nil
        label = nil
    }
}

/// Draws the foreign markers at the screen positions published by the view.
private struct ForeignMarkersOverlay: View {
    let view: VMES3View

    var body: some View {
        // `foreignMarkerScreenPositions` is observable and updates as the camera moves.
        ForEach(Array(view.foreignMarkerScreenPositions.keys), id: \.self) { marker in
            if let location = view.foreignMarkerScreenPositions[marker]?.location {
                Image(systemName: "star.circle.fill")
                    .font(.largeTitle)
                    .symbolRenderingMode(.multicolor)
                    .foregroundStyle(.yellow)
                    .shadow(radius: 4)
                    .position(location)
                    .allowsHitTesting(false)
            }
        }
    }
}

private extension VMES3Position {
    /// A position moved by a few meters (an approximation, valid over short distances).
    func offset(north: Double = 0, east: Double = 0) -> VMES3Position {
        let metersPerDegree = 111_320.0
        return VMES3Position(latitude: latitude + north / metersPerDegree,
                             longitude: longitude + east / (metersPerDegree * cos(latitude * .pi / 180)),
                             altitude: altitude)
    }
}
