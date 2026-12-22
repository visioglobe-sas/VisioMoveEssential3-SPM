//
//  CameraDemo.swift
//  VisioMoveEssential3Examples
//
//  Copyright (c) Visioglobe SAS. All rights reserved.
//

import SwiftUI
import VisioMoveEssential3

/// Camera moves: `goToGlobal`, `goToBuilding`, `goToFloor`, `goToPOI`, and `goTo(_:)` for a set of positions.
///
/// Each move returns a `VMES3CameraAnimation`: ignore it, or await `waitUntilFinished()` to chain moves.
struct CameraDemo: View {
    var body: some View {
        DemoMapScreen(demo: .camera) { view in
            CameraOptions(view: view)
        }
    }
}

private struct CameraOptions: View {
    let view: VMES3View

    @State private var pitch = 45.0
    @State private var duration = 1.0
    @State private var tour: Task<Void, Never>?
    @State private var gesturesEnabled = true

    private var venue: VMES3Venue { view.venue }
    private var animation: VMES3AnimationOptions {
        VMES3AnimationOptions(duration: duration, easing: .easeInOutCubic, pitch: pitch)
    }

    var body: some View {
        Form {
            Section("Animation") {
                LabeledContent("Pitch") {
                    Slider(value: $pitch, in: 0...80, step: 5) { Text("Pitch") }
                }
                LabeledContent("Duration") {
                    Slider(value: $duration, in: 0...3, step: 0.25) { Text("Duration") }
                }
            }

            Section("Go to") {
                Button("Whole venue", systemImage: "globe") {
                    view.goToGlobal(animation: animation)
                }
                ForEach(venue.venueLayout.buildings) { building in
                    Button(building.name, systemImage: "building.2") {
                        view.goToBuilding(building, animation: animation)
                    }
                }
                if let building = view.currentBuilding {
                    // `currentBuilding` and `currentFloor` are observable: the picker follows the map.
                    Picker("Floor", selection: Binding(
                        get: { view.currentFloor?.id ?? "" },
                        set: { id in
                            if let floor = building.floors.first(where: { $0.id == id }) {
                                view.goToFloor(floor, animation: animation)
                            }
                        }
                    )) {
                        ForEach(building.floors.reversed()) { floor in
                            Text(floor.name).tag(floor.id)
                        }
                    }
                }
                if let poi = venue.poi(id: VisioIsland.POI.officeTopFloor) {
                    Button("POI “\(poi.name)”", systemImage: "mappin") {
                        view.goToPOI(poi, animation: animation)
                    }
                }
                Button("All departure gates", systemImage: "square.dashed") {
                    // `goTo(_:)` frames a set of positions.
                    let gates = venue.pois.filter { poi in poi.categories.contains { $0.id == VisioIsland.Category.gates } }
                    view.goTo(gates.compactMap { venue.center(of: $0) }, animation: animation)
                }
            }

            Section {
                Button(tour == nil ? "Start a guided tour" : "Stop the tour",
                       systemImage: tour == nil ? "play" : "stop") {
                    toggleTour()
                }
            } header: {
                Text("Chained animations")
            } footer: {
                Text("Awaits each camera animation before starting the next one.")
            }

            Section("Camera") {
                Toggle("Zenithal mode", isOn: Bindable(view).isZenithalModeEnabled)
                Toggle("Gestures", isOn: $gesturesEnabled)
                    .onChange(of: gesturesEnabled) { _, enabled in
                        // `VMES3Camera` isn't observable: write its properties directly.
                        view.camera.isPanEnabled = enabled
                        view.camera.isZoomEnabled = enabled
                        view.camera.isRotationEnabled = enabled
                        view.camera.isPitchEnabled = enabled
                    }
            }
        }
        .onDisappear { tour?.cancel() }
    }

    private func toggleTour() {
        if let tour {
            tour.cancel()
            self.tour = nil
            return
        }
        let stops = [VisioIsland.POI.parking, VisioIsland.POI.museumCafe, VisioIsland.POI.mallRestaurant,
                     VisioIsland.POI.airportStarbucks, VisioIsland.POI.officeTopFloor].compactMap(venue.poi(id:))
        tour = Task {
            for (index, poi) in stops.enumerated() {
                let options = VMES3AnimationOptions(duration: 2, easing: .easeInOutSine,
                                                    heading: Double(index) * 72, pitch: 50)
                await view.goToPOI(poi, animation: options).waitUntilFinished()
                view.selectedPOIs = [poi]
                try? await Task.sleep(for: .seconds(1.5))
                if Task.isCancelled { break }
            }
            view.selectedPOIs = []
            await view.goToGlobal(animation: VMES3AnimationOptions(duration: 2)).waitUntilFinished()
            tour = nil
        }
    }
}
