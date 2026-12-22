//
//  VisioMoveEssential3ExamplesApp.swift
//  VisioMoveEssential3Examples
//
//  Copyright (c) Visioglobe SAS. All rights reserved.
//

import SwiftUI

/// A catalog of small, independent demos of the VisioMoveEssential3 SDK.
///
/// Each demo lives in its own file under `Demos/` and only uses the SDK's public API, so you can copy
/// the code you need into your app.
@main
struct VisioMoveEssential3ExamplesApp: App {
    var body: some Scene {
        WindowGroup {
            DemoListView()
        }
        #if os(visionOS)
        .defaultSize(width: 1280, height: 820)
        #endif
    }
}
