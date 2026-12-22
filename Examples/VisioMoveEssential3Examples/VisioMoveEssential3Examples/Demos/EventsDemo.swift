//
//  EventsDemo.swift
//  VisioMoveEssential3Examples
//
//  Copyright (c) Visioglobe SAS. All rights reserved.
//

import SwiftUI
import VisioMoveEssential3

/// Two ways to react to the map:
/// - observable properties of `VMES3View` (`currentExploreMode`, `currentFloor`, `selectedPOIs`…), read by SwiftUI;
/// - discrete events, from the `events()` async sequence.
struct EventsDemo: View {
    @State private var log: [String] = []

    var body: some View {
        DemoMapScreen(demo: .events) { view in
            InteractionOptions(view: view)
        } overlay: { view in
            EventLog(entries: log)
                .task {
                    // The subscription ends when the task is cancelled, that is when the map disappears.
                    for await event in view.events() {
                        if let description = describe(event) {
                            log.append(description)
                        }
                    }
                }
        }
    }

    private func describe(_ event: VMES3Event) -> String? {
        switch event {
        case .poiTapped(let tap):
            "Tapped \(tap.pois.first?.name ?? "the map")"
        case .poiDoubleTapped(let tap):
            "Double-tapped \(tap.pois.first?.name ?? "the map")"
        case .selectedPOIsChanged(let pois):
            "Selection: \(pois.map(\.name).formatted(.list(type: .and)))"
        case .currentFloorChanged(let change):
            "Floor: \(change.oldFloor?.name ?? "–") → \(change.newFloor?.name ?? "–")"
        case .exploreModeChanged(let mode):
            "Explore mode: \(mode.rawValue)"
        case .navigationStarted:
            "Navigation started"
        case .navigationStopped:
            "Navigation stopped"
        case .navigationInstructionReached(let instruction):
            "Instruction: \(instruction.detailedInstruction)"
        default:
            nil // Hover events are frequent on macOS and visionOS: they're ignored here.
        }
    }
}

private struct InteractionOptions: View {
    let view: VMES3View

    var body: some View {
        @Bindable var view = view
        Form {
            Section("State (observable properties)") {
                LabeledContent("Explore mode", value: view.currentExploreMode.rawValue)
                LabeledContent("Building", value: view.currentBuilding?.name ?? "–")
                LabeledContent("Floor", value: view.currentFloor?.name ?? "–")
                LabeledContent("Selection", value: view.selectedPOIs.map(\.name).formatted(.list(type: .and)))
            }

            Section("Interactions") {
                Toggle("Selection on tap", isOn: $view.isSelectionEnabled)
                Toggle("Hover highlight", isOn: $view.isHoverEnabled)
                Toggle("Move the camera on tap", isOn: $view.movesCameraOnTap)
                Toggle("Open buildings automatically", isOn: $view.opensBuildingsAutomatically)
            }
        }
    }
}
