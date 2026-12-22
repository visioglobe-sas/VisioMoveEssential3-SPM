//
//  LocalizationDemo.swift
//  VisioMoveEssential3Examples
//
//  Copyright (c) Visioglobe SAS. All rights reserved.
//

import SwiftUI
import VisioMoveEssential3

/// Localization: `VMES3Venue.locale` switches the venue content, the map labels, the route instructions,
/// and the built-in interface.
///
/// The SDK ships its strings in English and French. This app adds German and overrides “Go there” in
/// `VisioMoveEssential3.xcstrings`: the SDK looks up that table in the app first.
struct LocalizationDemo: View {
    var body: some View {
        DemoMapScreen(demo: .localization) { view in
            LocalizationOptions(view: view)
        }
    }
}

private struct LocalizationOptions: View {
    let view: VMES3View
    @State private var navigation: VMES3Navigation?

    private var venue: VMES3Venue { view.venue }

    /// The current locale, the locales of the venue bundle, plus the SDK and app languages.
    private var locales: [Locale] {
        let identifiers = [venue.locale.identifier] + venue.availableLocales.map(\.identifier) + ["en", "fr", "de"]
        var seen = Set<String>()
        return identifiers.filter { seen.insert($0).inserted }.map(Locale.init(identifier:))
    }

    var body: some View {
        // `VMES3Venue` is observable: reading `locale` here refreshes this view when it changes.
        let locale = venue.locale
        Form {
            Section {
                Picker("Language", selection: Bindable(venue).locale) {
                    ForEach(locales, id: \.identifier) { locale in
                        Text(locale.localizedString(forIdentifier: locale.identifier) ?? locale.identifier)
                            .tag(locale)
                    }
                }
            } footer: {
                Text("Venue languages: \(venue.availableLocales.map(\.identifier).formatted(.list(type: .and)))")
            }

            Section("Venue content") {
                ForEach([VisioIsland.POI.parking, VisioIsland.POI.museumCafe, VisioIsland.POI.departureGate],
                        id: \.self) { id in
                    if let poi = venue.poi(id: id) {
                        LabeledContent(poi.name, value: poi.floor?.name ?? "")
                    }
                }
            }

            Section("Route instructions") {
                if let navigation {
                    ForEach(Array(navigation.instructions.enumerated()), id: \.offset) { _, instruction in
                        Label(instruction.detailedInstruction, systemImage: instruction.maneuverType.symbolName)
                    }
                }
            }
            .id(locale.identifier)
        }
        .task {
            let request = VMES3NavigationRequest(origin: .id(VisioIsland.POI.trainStation),
                                                 destination: .id(VisioIsland.POI.officeTopFloor))
            navigation = try? venue.computeNavigation(request)
        }
    }
}
