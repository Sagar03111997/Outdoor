//
//  PointOfInterestContentData.swift
//  Outdoor-iOS
//
//  Created by Sagar Sahu on 6/4/23.
//

import Foundation

struct PointOfInterestContentData: Codable {
    let id: Int
    let pointOfInterestsId: Int
    let contentType: Int
    let sequence: Int
    let thumbnailContentURL: String
    let contentURL: String
    let dataModified: Int64
    let dataCreated: Int64
}
