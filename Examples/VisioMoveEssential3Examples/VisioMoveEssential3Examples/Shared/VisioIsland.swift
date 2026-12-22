//
//  VisioIsland.swift
//  VisioMoveEssential3Examples
//
//  Copyright (c) Visioglobe SAS. All rights reserved.
//

import VisioMoveEssential3

/// Identifiers of the VisioIsland demo venue, embedded in the app as `VisioIsland.bundle`.
///
/// Replace them with the identifiers of your own venue (see the venue's `map.root.json`, or list
/// `VMES3Venue.pois`, `VMES3Venue.categories`, and `VMES3Venue.venueLayout` at runtime).
enum VisioIsland {
    /// The name of the bundle embedded in the app.
    static let bundleName = "VisioIsland.bundle"

    /// Some POIs, used by the demos.
    enum POI {
        static let parking = "parking01"
        static let trainStation = "trainstation01"
        static let officeEntrance = "B4-UL00-ENTRY01"
        static let officeInfo = "B4-UL00-ID0013"
        static let officeTopFloor = "B4-UL05-ID0001"
        static let museumCafe = "B1-UL00-ID0038"
        static let mallRestaurant = "B3-UL00-ID0067"
        static let airportStarbucks = "B2-UL01-ID0047"
        static let departureGate = "B2-UL01-ID0001"
    }

    /// Some categories, used by the demos.
    enum Category {
        static let restaurants = "2"
        static let cafes = "3"
        static let gates = "5"
        static let toilets = "6"
    }
}

/// Where a demo loads its venue from.
enum VenueSource: Hashable {
    /// The bundle embedded in the app.
    case embedded
    /// A map published on the Visioglobe map server, identified by its hash.
    case published(mapHash: String, ignoresCache: Bool)

    func loadOptions() throws -> VMES3LoadOptions {
        switch self {
        case .embedded:
            guard let options = VMES3LoadOptions(bundleNamed: VisioIsland.bundleName) else {
                throw VisioMoveEssential3Error.venueNotFound("\(VisioIsland.bundleName) is missing from the app resources")
            }
            return options
        case .published(let mapHash, let ignoresCache):
            return VMES3LoadOptions(mapHash: mapHash, ignoresCache: ignoresCache)
        }
    }
}
