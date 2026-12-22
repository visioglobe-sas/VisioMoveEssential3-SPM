//
//  PublishedMapDemo.swift
//  VisioMoveEssential3Examples
//
//  Copyright (c) Visioglobe SAS. All rights reserved.
//

import SwiftUI
import VisioMoveEssential3

/// Loads a map published on the Visioglobe map server, from its hash (`vg_maphash`).
///
/// The SDK downloads the map once, then reads it from its cache, also offline.
/// Enter the hash of one of your published maps.
struct PublishedMapDemo: View {
    @AppStorage("PublishedMapDemo.mapHash") private var mapHash = ""
    @State private var ignoresCache = false
    @State private var source: VenueSource?

    var body: some View {
        if let source {
            DemoMapScreen(demo: .publishedMap, source: source)
                .toolbar {
                    ToolbarItem(placement: .cancellationAction) {
                        Button("Change map", systemImage: "arrow.uturn.backward") { self.source = nil }
                    }
                }
        } else {
            Form {
                Section {
                    TextField("Map hash", text: $mapHash)
                        .autocorrectionDisabled()
                        #if os(iOS)
                        .textInputAutocapitalization(.never)
                        #endif
                    Toggle("Download again (ignore the cache)", isOn: $ignoresCache)
                } footer: {
                    Text("The hash of a map published on the Visioglobe map server, as in `?vg_maphash=…`.")
                }
                Button("Load the map", systemImage: "icloud.and.arrow.down") {
                    source = .published(mapHash: mapHash.trimmingCharacters(in: .whitespaces), ignoresCache: ignoresCache)
                }
                .disabled(mapHash.trimmingCharacters(in: .whitespaces).isEmpty)
            }
            .formStyle(.grouped)
            .navigationTitle(Demo.publishedMap.title)
        }
    }
}
