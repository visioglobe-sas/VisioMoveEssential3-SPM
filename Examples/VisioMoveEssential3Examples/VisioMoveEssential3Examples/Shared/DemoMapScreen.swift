//
//  DemoMapScreen.swift
//  VisioMoveEssential3Examples
//
//  Copyright (c) Visioglobe SAS. All rights reserved.
//

import SwiftUI
import VisioMoveEssential3

/// The screen shared by the demos: it loads a venue, creates its view, and displays it.
///
/// This is the typical integration of the SDK:
/// 1. Keep one `VisioMoveEssential3` instance for the lifetime of the screen.
/// 2. Load the venue with `loadVenue(_:)`, then create its view with `createView(venue:options:)`.
/// 3. Display the view with `VMES3MapView`, and `VMES3LoaderView` while loading.
/// 4. Unload the venue when the screen disappears.
///
/// A demo can add an options panel (shown in an inspector) and an overlay on top of the map.
struct DemoMapScreen<Options: View, Overlay: View>: View {
    let demo: Demo
    var source: VenueSource = .embedded
    var viewOptions = VMES3ViewCreateOptions()
    /// Called once, when the view is ready.
    var onViewCreated: (VMES3View) -> Void = { _ in }
    @ViewBuilder var options: (VMES3View) -> Options
    @ViewBuilder var overlay: (VMES3View) -> Overlay

    @State private var sdk = VisioMoveEssential3()
    @State private var mapView: VMES3View?
    @State private var loadingError: Error?
    @State private var showsOptions = false

    var body: some View {
        ZStack {
            if let mapView {
                VMES3MapView(view: mapView)
                    .overlay { overlay(mapView) }
            }
            VMES3LoaderView(visioMoveEssential3: sdk, error: loadingError)
        }
        .navigationTitle(demo.title)
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
        .toolbar {
            if hasOptions, mapView != nil {
                ToolbarItem(placement: .primaryAction) {
                    Button("Options", systemImage: "slider.horizontal.3") {
                        showsOptions.toggle()
                    }
                }
            }
        }
        .optionsPanel(isPresented: $showsOptions) {
            if let mapView {
                options(mapView)
                    .formStyle(.grouped)
            }
        }
        .task { await load() }
        .onDisappear { unload() }
    }

    private var hasOptions: Bool { Options.self != EmptyView.self }

    private func load() async {
        do {
            let venue = try await sdk.loadVenue(source.loadOptions())
            let view = try await sdk.createView(venue: venue, options: viewOptions)
            // The demo may have been closed while loading.
            guard !Task.isCancelled else {
                try? sdk.unloadVenue(venue)
                return
            }
            view.goToGlobal(animation: .immediate)
            onViewCreated(view)
            mapView = view
        } catch {
            loadingError = error
        }
    }

    private func unload() {
        // Unloading the venue also destroys its views.
        if let mapView {
            try? sdk.unloadVenue(mapView.venue)
        }
        mapView = nil
    }
}

extension DemoMapScreen where Overlay == EmptyView {
    init(demo: Demo, source: VenueSource = .embedded, viewOptions: VMES3ViewCreateOptions = VMES3ViewCreateOptions(),
         onViewCreated: @escaping (VMES3View) -> Void = { _ in },
         @ViewBuilder options: @escaping (VMES3View) -> Options) {
        self.init(demo: demo, source: source, viewOptions: viewOptions, onViewCreated: onViewCreated,
                  options: options, overlay: { _ in EmptyView() })
    }
}

extension DemoMapScreen where Options == EmptyView, Overlay == EmptyView {
    init(demo: Demo, source: VenueSource = .embedded, viewOptions: VMES3ViewCreateOptions = VMES3ViewCreateOptions(),
         onViewCreated: @escaping (VMES3View) -> Void = { _ in }) {
        self.init(demo: demo, source: source, viewOptions: viewOptions, onViewCreated: onViewCreated,
                  options: { _ in EmptyView() }, overlay: { _ in EmptyView() })
    }
}

// MARK: - Helpers

private extension View {
    /// Presents the options of a demo next to the map: an inspector on iOS and macOS (a sheet on iPhone),
    /// an ornament on visionOS.
    func optionsPanel<Content: View>(isPresented: Binding<Bool>, @ViewBuilder content: () -> Content) -> some View {
        #if os(visionOS)
        ornament(visibility: isPresented.wrappedValue ? .visible : .hidden, attachmentAnchor: .scene(.trailing),
                 contentAlignment: .leading) {
            content()
                .frame(width: 380, height: 560)
                .glassBackgroundEffect()
        }
        #else
        inspector(isPresented: isPresented) {
            content()
                .inspectorColumnWidth(min: 280, ideal: 340, max: 420)
                .presentationDetents([.medium, .large])
                .presentationBackgroundInteraction(.enabled(upThrough: .medium))
        }
        #endif
    }
}

extension Duration {
    /// "5 min", "less than a minute"…
    var shortDescription: String {
        components.seconds < 60
            ? String(localized: "less than a minute")
            : formatted(.units(allowed: [.hours, .minutes], width: .abbreviated))
    }
}

extension Double {
    /// A distance in meters, formatted for the current locale.
    var formattedDistance: String {
        Measurement(value: self, unit: UnitLength.meters).formatted(.measurement(width: .abbreviated, usage: .road))
    }
}
