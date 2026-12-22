//
//  SearchDemo.swift
//  VisioMoveEssential3Examples
//
//  Copyright (c) Visioglobe SAS. All rights reserved.
//

import SwiftUI
import VisioMoveEssential3

/// A custom search interface built from the venue's data model: POIs, categories, floors, and buildings.
///
/// The built-in search is hidden with `hiddenUIParts`; the rest of the built-in interface stays.
struct SearchDemo: View {
    var body: some View {
        DemoMapScreen(demo: .search, onViewCreated: { view in
            view.hiddenUIParts.insert(.search)
        }) { view in
            POISearch(view: view)
        }
    }
}

private struct POISearch: View {
    let view: VMES3View

    @State private var query = ""
    @State private var category: VMES3Category?

    private var venue: VMES3Venue { view.venue }

    /// Named POIs that match the query and the category, sorted by name.
    private var results: [VMES3POI] {
        venue.pois
            .filter { !$0.name.isEmpty }
            .filter { poi in category.map { selected in poi.categories.contains { $0 === selected } } ?? true }
            .filter { query.isEmpty || $0.name.localizedStandardContains(query) }
            .sorted { $0.name.localizedStandardCompare($1.name) == .orderedAscending }
    }

    var body: some View {
        Form {
            Section {
                TextField("Search", text: $query)
                    .textFieldStyle(.roundedBorder)
                Picker("Category", selection: $category) {
                    Text("All").tag(VMES3Category?.none)
                    ForEach(venue.categories) { category in
                        Text(category.name).tag(VMES3Category?.some(category))
                    }
                }
            }

            // `selectedPOIs` is observable: it also changes when the user taps the map.
            if let poi = view.selectedPOIs.first {
                Section("Selected") {
                    POIDetails(poi: poi, venue: venue)
                }
            }

            Section("\(results.count) results") {
                ForEach(results) { poi in
                    Button {
                        view.selectedPOIs = [poi]
                        view.goToPOI(poi, animation: VMES3AnimationOptions(pitch: 45))
                    } label: {
                        VStack(alignment: .leading) {
                            Text(poi.name)
                            Text(location(of: poi))
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                        .contentShape(.rect)
                    }
                    .buttonStyle(.plain)
                }
            }
        }
    }

    private func location(of poi: VMES3POI) -> String {
        [poi.floor?.building?.name, poi.floor?.name].compactMap(\.self).joined(separator: " · ")
    }
}

/// The details of a POI: localized name and description, categories, and custom data.
private struct POIDetails: View {
    let poi: VMES3POI
    let venue: VMES3Venue

    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            Text(poi.name).font(.headline)
            if !poi.categories.isEmpty {
                Text(poi.categories.map(\.name).formatted(.list(type: .and)))
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
            }
            // Descriptions are attributed strings (converted from the HTML of the venue).
            if let details = poi.details {
                Text(details).font(.callout)
            }
            ForEach(venue.customData(for: poi).sorted(by: { $0.key < $1.key }), id: \.key) { key, value in
                LabeledContent(key, value: value).font(.caption)
            }
        }
    }
}
