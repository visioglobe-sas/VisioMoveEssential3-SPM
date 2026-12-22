//
//  RoutingDemo.swift
//  VisioMoveEssential3Examples
//
//  Copyright (c) Visioglobe SAS. All rights reserved.
//

import SwiftUI
import VisioMoveEssential3

/// Routes: the venue computes a `VMES3Navigation`, the view displays it as a `VMES3NavigationTrace`.
///
/// The demo builds its own route interface. To use the built-in route planner instead, just let the user
/// tap “Go there” in the POI details of the built-in interface.
struct RoutingDemo: View {
    var body: some View {
        DemoMapScreen(demo: .routing) { view in
            RoutingOptions(view: view)
        }
    }
}

/// A POI the user can choose as an origin or a destination.
private struct Stop: Hashable, Identifiable {
    let id: String
    let title: String

    static let all = [
        Stop(id: VisioIsland.POI.parking, title: "Parking 01"),
        Stop(id: VisioIsland.POI.trainStation, title: "Train station 01"),
        Stop(id: VisioIsland.POI.museumCafe, title: "Museum café"),
        Stop(id: VisioIsland.POI.mallRestaurant, title: "Mall restaurant"),
        Stop(id: VisioIsland.POI.departureGate, title: "Departure gate 1"),
        Stop(id: VisioIsland.POI.officeTopFloor, title: "Office L5-01"),
    ]
}

/// Predefined trace colors, applied through `VMES3NavigationTrace.style`.
private enum TraceStyle: String, CaseIterable, Identifiable {
    case standard = "Default", green = "Green", orange = "Orange"
    var id: Self { self }

    var style: VMES3NavigationTraceStyle {
        var style = VMES3NavigationTraceStyle()
        switch self {
        case .standard: break
        case .green:
            style.previewColor = .green
            style.progressColor = .green
            style.progressOutlineColor = .mint
        case .orange:
            style.previewColor = .orange
            style.progressColor = .orange
            style.progressOutlineColor = .red
        }
        return style
    }
}

private struct RoutingOptions: View {
    let view: VMES3View

    @State private var origin = Stop.all[0]
    @State private var destination = Stop.all[5]
    @State private var isAccessible = false
    @State private var requestType = VMES3NavigationRequestType.fastest
    @State private var traceStyle = TraceStyle.standard
    @State private var customMarkers = true
    @State private var errorMessage: String?

    private var venue: VMES3Venue { view.venue }

    var body: some View {
        Form {
            Section("Request") {
                Picker("From", selection: $origin) {
                    ForEach(Stop.all) { Text($0.title).tag($0) }
                }
                Picker("To", selection: $destination) {
                    ForEach(Stop.all) { Text($0.title).tag($0) }
                }
                Picker("Type", selection: $requestType) {
                    Text("Fastest").tag(VMES3NavigationRequestType.fastest)
                    Text("Shortest").tag(VMES3NavigationRequestType.shortest)
                }
                .pickerStyle(.segmented)
                Toggle("Accessible (no stairs)", isOn: $isAccessible)
                Toggle("Custom SwiftUI markers", isOn: $customMarkers)
                Button("Compute the route", systemImage: "point.topleft.down.to.point.bottomright.curvepath") {
                    computeRoute()
                }
                Button("Visit several stops (optimized)", systemImage: "point.3.connected.trianglepath.dotted") {
                    computeMultiDestinationRoute()
                }
                if let errorMessage {
                    Text(errorMessage).foregroundStyle(.red)
                }
            }

            // `currentNavigationTrace` is observable: this section appears as soon as a route is displayed.
            if let trace = view.currentNavigationTrace {
                Section("Route") {
                    LabeledContent("Length", value: trace.navigation.length.formattedDistance)
                    LabeledContent("Duration", value: Duration.seconds(trace.navigation.duration).shortDescription)
                    Picker("Trace color", selection: $traceStyle) {
                        ForEach(TraceStyle.allCases) { Text($0.rawValue).tag($0) }
                    }
                    .onChange(of: traceStyle) { _, newValue in trace.style = newValue.style }
                    HStack {
                        Button("Previous", systemImage: "chevron.left") { view.showPreviousInstruction() }
                        Spacer()
                        Button("Next", systemImage: "chevron.right") { view.showNextInstruction() }
                    }
                    .buttonStyle(.bordered)
                    Button("Stop", systemImage: "xmark", role: .destructive) {
                        view.currentNavigationTrace = nil
                    }
                }

                Section("Instructions") {
                    ForEach(Array(trace.navigation.instructions.enumerated()), id: \.offset) { _, instruction in
                        Button {
                            // Shows the instruction on the map, like the built-in step-by-step panel.
                            view.currentNavigationInstruction = instruction
                        } label: {
                            InstructionRow(instruction: instruction,
                                           isCurrent: instruction === view.currentNavigationInstruction)
                        }
                        .buttonStyle(.plain)
                    }
                }
            }
        }
    }

    private func computeRoute() {
        run(VMES3NavigationRequest(origin: .id(origin.id), destination: .id(destination.id),
                                   type: requestType, isAccessible: isAccessible))
    }

    private func computeMultiDestinationRoute() {
        // `optimize` reorders the destinations to get the shortest overall route.
        let request = VMES3NavigationRequestMultiDestination(
            origin: .id(VisioIsland.POI.parking),
            destinations: [.id(VisioIsland.POI.departureGate), .id(VisioIsland.POI.museumCafe),
                           .id(VisioIsland.POI.mallRestaurant)],
            optimize: true, type: requestType, isAccessible: isAccessible)
        do {
            display(try venue.computeNavigationMultiDestination(request))
        } catch {
            errorMessage = error.localizedDescription
        }
    }

    private func run(_ request: VMES3NavigationRequest) {
        do {
            display(try venue.computeNavigation(request))
        } catch {
            // For example `originOutOfNetwork` or `poiNotNavigable`.
            errorMessage = error.localizedDescription
        }
    }

    private func display(_ navigation: VMES3Navigation) {
        errorMessage = nil
        var markerRenderer: VMES3NavigationMarkerRenderer?
        if customMarkers {
            markerRenderer = { context in AnyView(RouteMarker(context: context)) }
        }
        let trace = venue.createNavigationTrace(navigation, markerRenderer: markerRenderer)
        trace.style = traceStyle.style
        view.currentNavigationTrace = trace
        // Frame the whole route.
        view.goTo(navigation.instructions.flatMap(\.segmentPositions))
    }
}

/// A row of the instruction list.
private struct InstructionRow: View {
    let instruction: VMES3NavigationInstruction
    let isCurrent: Bool

    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: instruction.maneuverType.symbolName)
                .frame(width: 28)
                .foregroundStyle(isCurrent ? Color.accentColor : .secondary)
            VStack(alignment: .leading) {
                Text(instruction.detailedInstruction)
                    .fontWeight(isCurrent ? .semibold : .regular)
                Text("\(instruction.floor.name) · \(instruction.length.formattedDistance)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .contentShape(.rect)
    }
}

/// A SwiftUI marker drawn at the start, the end, the floor changes, and the waypoints of the route.
private struct RouteMarker: View {
    let context: VMES3NavigationMarkerContext

    var body: some View {
        Image(systemName: symbol)
            .font(.headline)
            .foregroundStyle(.white)
            .frame(width: 32, height: 32)
            .background(color, in: .circle)
            .overlay(Circle().stroke(.white, lineWidth: 2))
            .shadow(radius: 3)
    }

    private var symbol: String {
        switch context.kind {
        case .start: "figure.walk"
        case .end: "flag.checkered"
        case .waypoint: "mappin"
        case .modalityChange: "arrow.triangle.2.circlepath"
        case .floorChange:
            switch context.floorChangeDirection {
            case .up: "arrow.up"
            case .down: "arrow.down"
            default: "arrow.up.arrow.down"
            }
        @unknown default: "circle"
        }
    }

    private var color: Color {
        switch context.kind {
        case .start: .green
        case .end: .red
        default: .blue
        }
    }
}
