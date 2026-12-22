//
//  AppearanceDemo.swift
//  VisioMoveEssential3Examples
//
//  Copyright (c) Visioglobe SAS. All rights reserved.
//

import SwiftUI
import VisioMoveEssential3

/// Appearance: colors, color scheme, and the parts of the built-in interface.
///
/// Rendering options that can't change after creation (shadows, projection…) are set with
/// `VMES3ViewCreateOptions` when creating the view.
struct AppearanceDemo: View {
    var body: some View {
        DemoMapScreen(demo: .appearance) { view in
            AppearanceOptions(view: view)
        }
    }
}

private enum Scheme: String, CaseIterable, Identifiable {
    case system = "System", light = "Light", dark = "Dark"
    var id: Self { self }
    var colorScheme: ColorScheme? {
        switch self {
        case .system: nil
        case .light: .light
        case .dark: .dark
        }
    }
}

private struct AppearanceOptions: View {
    let view: VMES3View
    @State private var scheme = Scheme.system

    var body: some View {
        @Bindable var view = view
        Form {
            Section("Colors") {
                Picker("Color scheme", selection: $scheme) {
                    ForEach(Scheme.allCases) { Text($0.rawValue).tag($0) }
                }
                .pickerStyle(.segmented)
                .onChange(of: scheme) { _, newValue in view.colorScheme = newValue.colorScheme }
                ColorPicker("Accent", selection: $view.accentColor)
                ColorPicker("Accent text", selection: $view.textAccentColor)
                ColorPicker("Selected surfaces", selection: $view.surfaceSelectionColor)
            }

            Section {
                Toggle("Built-in interface", isOn: $view.showsBuiltInUI)
                ForEach(VMES3UIPart.allCases, id: \.self) { part in
                    Toggle(part.title, isOn: Binding(
                        get: { !view.hiddenUIParts.contains(part) },
                        set: { visible in
                            if visible { view.hiddenUIParts.remove(part) } else { view.hiddenUIParts.insert(part) }
                        }
                    ))
                    .disabled(!view.showsBuiltInUI)
                }
            } header: {
                Text("Built-in interface")
            } footer: {
                Text("Hide the whole interface to build your own, or only some of its parts.")
            }
        }
    }
}

private extension VMES3UIPart {
    var title: String {
        switch self {
        case .floorSelector: "Floor selector"
        case .navigation: "Route planner"
        case .poiDetails: "POI details"
        case .search: "Search"
        case .userTracking: "Tracking button"
        case .compass: "Compass"
        @unknown default: rawValue
        }
    }
}
