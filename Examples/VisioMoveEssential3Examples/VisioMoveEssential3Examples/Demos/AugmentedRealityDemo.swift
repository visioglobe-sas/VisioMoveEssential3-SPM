//
//  AugmentedRealityDemo.swift
//  VisioMoveEssential3Examples
//
//  Copyright (c) Visioglobe SAS. All rights reserved.
//

#if os(iOS)
import SwiftUI
import VisioMoveEssential3

/// Augmented reality: the same venue and API, rendered on a real surface seen by the camera.
///
/// Requires a device (not the simulator) and the `NSCameraUsageDescription` key in the app's Info.plist.
struct AugmentedRealityDemo: View {
    var body: some View {
        DemoMapScreen(demo: .augmentedReality,
                      viewOptions: VMES3ViewCreateOptions(renderingMode: .augmentedReality)) { view in
            Form {
                Section {
                    Toggle("Move the map with gestures", isOn: Bindable(view).allowsCameraMotionInAugmentedReality)
                } footer: {
                    Text("When off, the map stays anchored where it was placed.")
                }
            }
        }
    }
}
#endif
