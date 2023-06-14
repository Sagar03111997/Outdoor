//
//  PointOfInterestContentData.swift
//  Outdoor-iOS
//
//  Created by Sagar Sahu on 6/4/23.
//

import Foundation

struct PointOfInterestContentData: Codable {
    var images: [String]?
    var audio: [String]?
    var videos: [String]?
    var description: [String]?
    
    enum CodingKeys: String, CodingKey {
        case images = "0"
        case audio = "1"
        case videos = "2"
        case description = "4"
    }
}
