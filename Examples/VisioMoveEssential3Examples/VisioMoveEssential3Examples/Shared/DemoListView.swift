//
//  DemoListView.swift
//  VisioMoveEssential3Examples
//
//  Copyright (c) Visioglobe SAS. All rights reserved.
//

import SwiftUI
import VisioMoveEssential3

/// The list of demos, with the selected demo as the detail.
struct DemoListView: View {
    @State private var selection: Demo?

    var body: some View {
        NavigationSplitView {
            List(Demo.allCases, selection: $selection) { demo in
                NavigationLink(value: demo) {
                    Label {
                        VStack(alignment: .leading, spacing: 2) {
                            Text(demo.title)
                            Text(demo.summary)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                        }
                    } icon: {
                        Image(systemName: demo.systemImage)
                    }
                }
            }
            .navigationTitle("VisioMoveEssential3")
            .safeAreaInset(edge: .bottom) {
                Text("SDK version \(VisioMoveEssential3.version)")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .padding(.bottom, 8)
            }
            #if os(macOS)
            .navigationSplitViewColumnWidth(min: 260, ideal: 300)
            #endif
        } detail: {
            if let selection {
                // A new identity for each demo: the previous demo disappears and releases its venue.
                selection.destination
                    .id(selection)
            } else {
                ContentUnavailableView("Choose a Demo", systemImage: "map",
                                       description: Text("Each demo loads the VisioIsland venue and shows one feature of the SDK."))
            }
        }
    }
}

#Preview {
    DemoListView()
}
