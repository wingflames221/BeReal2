//
//  Post.swift
//  BeReal
//
//  Created by shaun amoah on 9/29/25.
//

import Foundation
import ParseSwift
import CoreLocation

struct Post: ParseObject {
    // Required by ParseObject
    var objectId: String?
    var createdAt: Date?
    var updatedAt: Date?
    var ACL: ParseACL?
    var originalData: Data?

    // Custom properties
    var caption: String?
    var user: User?
    var imageFile: ParseFile?
    var location: ParseGeoPoint?
}

// Helper to create ParseGeoPoint from CLLocation
extension Post {
    mutating func setLocation(from clLocation: CLLocation) {
        self.location = try? ParseGeoPoint(latitude: clLocation.coordinate.latitude,
                                          longitude: clLocation.coordinate.longitude)
    }
}
