//
//  PositionTrackingDemo.swift
//  VisioMoveEssential3Examples
//
//  Copyright (c) Visioglobe SAS. All rights reserved.
//

import CoreLocation
import SwiftUI
import VisioMoveEssential3

/// Position tracking: the app provides the positions, the view displays them and follows the route.
///
/// The demo simulates a user walking from the parking to an office. In your app, call
/// `updateTrackedPosition(_:accuracy:animation:)` with the positions of your indoor positioning system,
/// or of Core Location (`VMES3Position(location.coordinate)`).
struct PositionTrackingDemo: View {
    @State private var simulator = WalkSimulator()

    var body: some View {
        DemoMapScreen(demo: .positionTracking) { view in
            TrackingOptions(view: view, simulator: simulator)
        } overlay: { view in
            // The overlay lives as long as the map: it observes the events and stops the walk.
            EventLog(entries: simulator.log)
                .task { await simulator.observeEvents(of: view) }
                .onDisappear { simulator.stop(view) }
        }
    }
}

/// Simulates a user walking along a route.
@MainActor
@Observable
final class WalkSimulator {
    var speed = 1.4
    var accuracy = 3.0
    var leavesRoute = false
    private(set) var log: [String] = []
    private(set) var isWalking = false
    @ObservationIgnored private var task: Task<Void, Never>?

    func start(_ view: VMES3View) {
        let venue = view.venue
        let request = VMES3NavigationRequest(origin: .id(VisioIsland.POI.parking),
                                             destination: .id(VisioIsland.POI.officeTopFloor))
        guard let navigation = try? venue.computeNavigation(request) else { return }
        view.currentNavigationTrace = venue.createNavigationTrace(navigation)
        view.isPositionTrackingEnabled = true
        view.trackingMode = .follow
        log = []
        isWalking = true

        let path = navigation.instructions.flatMap(\.segmentPositions)
        task = Task { [weak self] in
            let interval = 0.5
            var walked = 0.0
            for (from, to) in zip(path, path.dropFirst()) {
                guard let self else { return }
                let length = venue.distance(from: from, to: to)
                let steps = max(1, Int(length / (speed * interval)))
                view.updateTrackedHeading(from.bearing(to: to))
                for step in 1...steps {
                    var position = from.interpolated(to: to, fraction: Double(step) / Double(steps))
                    let half = navigation.length / 2
                    if leavesRoute, walked > half, walked < half + 30 {
                        position.latitude += 0.0002 // About 20 m north of the route.
                    }
                    view.updateTrackedPosition(position, accuracy: accuracy,
                                               animation: VMES3AnimationOptions(duration: interval, easing: .linear))
                    try? await Task.sleep(for: .seconds(interval))
                    if Task.isCancelled { return }
                }
                walked += length
            }
            self?.isWalking = false
        }
    }

    func stop(_ view: VMES3View) {
        task?.cancel()
        task = nil
        isWalking = false
        view.isPositionTrackingEnabled = false
        view.currentNavigationTrace = nil
    }

    /// The tracking events of the view; the loop ends with the calling task.
    func observeEvents(of view: VMES3View) async {
        for await event in view.events() {
            switch event {
            case .firstTrackedPositionReceived:
                log.append("First position received")
            case .navigationInstructionReached(let instruction):
                log.append(instruction.detailedInstruction)
            case .trackedPositionLeftRoute:
                log.append("⚠️ Left the route")
            default:
                break
            }
        }
    }
}

private struct TrackingOptions: View {
    let view: VMES3View
    @Bindable var simulator: WalkSimulator

    var body: some View {
        Form {
            Section {
                Button(simulator.isWalking ? "Stop" : "Start walking",
                       systemImage: simulator.isWalking ? "stop.fill" : "figure.walk") {
                    simulator.isWalking ? simulator.stop(view) : simulator.start(view)
                }
                Toggle("Leave the route halfway", isOn: $simulator.leavesRoute)
            } footer: {
                Text("Computes a route from the parking to the office L5-01, then simulates positions along it.")
            }

            Section("Simulation") {
                LabeledContent("Speed") {
                    Slider(value: $simulator.speed, in: 0.5...5) { Text("Speed") }
                }
                LabeledContent("Accuracy") {
                    Slider(value: $simulator.accuracy, in: 0...10) { Text("Accuracy") }
                }
            }

            Section("Display") {
                // `trackingMode` and `trackedPositionColor` are observable properties of the view.
                Picker("Camera", selection: Bindable(view).trackingMode) {
                    Text("Free").tag(VMES3TrackingMode.none)
                    Text("Follow").tag(VMES3TrackingMode.follow)
                    Text("Follow with heading").tag(VMES3TrackingMode.followWithHeading)
                }
                ColorPicker("Position color", selection: Bindable(view).trackedPositionColor)
            }
        }
    }
}

/// The last events, displayed on top of the map.
struct EventLog: View {
    let entries: [String]

    var body: some View {
        VStack(alignment: .leading, spacing: 4) {
            ForEach(Array(entries.suffix(6).enumerated()), id: \.offset) { _, entry in
                Text(entry)
                    .font(.caption.monospaced())
                    .lineLimit(2)
            }
        }
        .padding(10)
        .frame(maxWidth: 360, alignment: .leading)
        .background(.regularMaterial, in: .rect(cornerRadius: 12))
        .opacity(entries.isEmpty ? 0 : 1)
        .padding()
        .frame(maxWidth: .infinity, maxHeight: .infinity, alignment: .bottomLeading)
        .allowsHitTesting(false)
    }
}

private extension VMES3Position {
    /// Linear interpolation, good enough over the few meters between two route points.
    func interpolated(to other: VMES3Position, fraction: Double) -> VMES3Position {
        var altitude = other.altitude
        if let start = self.altitude, let end = other.altitude {
            altitude = start + (end - start) * fraction
        }
        return VMES3Position(latitude: latitude + (other.latitude - latitude) * fraction,
                             longitude: longitude + (other.longitude - longitude) * fraction,
                             altitude: altitude)
    }

    /// The heading from this position to another, in degrees clockwise from north.
    func bearing(to other: VMES3Position) -> CLLocationDirection {
        let lat1 = latitude * .pi / 180, lat2 = other.latitude * .pi / 180
        let deltaLon = (other.longitude - longitude) * .pi / 180
        let y = sin(deltaLon) * cos(lat2)
        let x = cos(lat1) * sin(lat2) - sin(lat1) * cos(lat2) * cos(deltaLon)
        return (atan2(y, x) * 180 / .pi + 360).truncatingRemainder(dividingBy: 360)
    }
}
