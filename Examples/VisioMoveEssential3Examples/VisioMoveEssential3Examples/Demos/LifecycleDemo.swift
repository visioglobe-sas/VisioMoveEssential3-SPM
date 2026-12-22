//
//  LifecycleDemo.swift
//  VisioMoveEssential3Examples
//
//  Copyright (c) Visioglobe SAS. All rights reserved.
//

import SwiftUI
import VisioMoveEssential3

/// The lifecycle of the SDK objects, step by step:
/// `loadVenue` → `createView` (one or several) → `destroyView` → `unloadVenue`.
///
/// A venue can be displayed in several views: dynamic content and surface colors are shared,
/// while each view has its own camera, selection, and route.
struct LifecycleDemo: View {
    @State private var sdk = VisioMoveEssential3()
    @State private var venue: VMES3Venue?
    @State private var views: [VMES3View] = []
    @State private var error: Error?

    var body: some View {
        VStack(spacing: 0) {
            controls
                .padding()
            Divider()
            ZStack {
                if views.isEmpty {
                    ContentUnavailableView(venue == nil ? "No Venue Loaded" : "No View",
                                           systemImage: venue == nil ? "tray" : "rectangle.dashed",
                                           description: Text(venue == nil ? "Load the venue first." : "Create a view to display the venue."))
                } else {
                    HStack(spacing: 1) {
                        ForEach(views, id: \.id) { view in
                            VMES3MapView(view: view)
                        }
                    }
                }
                VMES3LoaderView(visioMoveEssential3: sdk, error: error)
            }
        }
        .navigationTitle(Demo.lifecycle.title)
        #if os(iOS)
        .navigationBarTitleDisplayMode(.inline)
        #endif
        .onDisappear {
            if let venue { try? sdk.unloadVenue(venue) }
        }
    }

    private var controls: some View {
        // Wraps on narrow screens.
        ViewThatFits {
            HStack { buttons }
            VStack { buttons }
        }
        .buttonStyle(.bordered)
        .disabled(sdk.isLoading)
    }

    @ViewBuilder
    private var buttons: some View {
        Button("Load venue", systemImage: "tray.and.arrow.down") {
            Task { await loadVenue() }
        }
        .disabled(venue != nil)
        Button("Create view", systemImage: "plus.rectangle") {
            Task { await createView() }
        }
        .disabled(venue == nil || views.count >= 2)
        Button("Destroy view", systemImage: "minus.rectangle") {
            if let view = views.popLast() { sdk.destroyView(view) }
        }
        .disabled(views.isEmpty)
        Button("Unload venue", systemImage: "eject", role: .destructive) {
            if let venue { try? sdk.unloadVenue(venue) } // Also destroys its views.
            venue = nil
            views = []
        }
        .disabled(venue == nil)
    }

    private func loadVenue() async {
        error = nil
        do {
            venue = try await sdk.loadVenue(VenueSource.embedded.loadOptions())
            await createView()
        } catch {
            self.error = error
        }
    }


    private func createView() async {
        guard let venue else { return }
        // The second view is a top view, to show that views of the same venue are independent.
        let options = VMES3ViewCreateOptions(isZenithalModeEnabled: !views.isEmpty)
        do {
            let view = try await sdk.createView(venue: venue, options: options)
            view.goToGlobal(animation: .immediate)
            views.append(view)
        } catch {
            self.error = error
        }
    }
}

private extension VMES3View {
    /// An identity for `ForEach`: `VMES3View` is a class, but isn't `Hashable`.
    var id: ObjectIdentifier { ObjectIdentifier(self) }
}
