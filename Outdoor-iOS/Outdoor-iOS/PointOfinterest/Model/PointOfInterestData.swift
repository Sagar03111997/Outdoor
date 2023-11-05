//
//  PointOfInterestData.swift
//  Outdoor-iOS
//
//  Created by Sagar Sahu on 4/2/23.

import Foundation

struct PointOfInterestData: Decodable {
    var id: Int = 0
    var chaptersId: Int = 0  // Corrected the field name
    var description: String? = ""
    var title: String? = ""
    var thumbnailDefaultontentURL: String? = ""
    var defaultContentURL: String? = ""
    var dateCreated: Int?  // Adjusted type to Int
    var longitude: Double = 0.0
    var latitude: Double = 0.0

    enum CodingKeys: String, CodingKey {  // Renamed to CodingKeys
        case id
        case chaptersId
        case description
        case title
        case thumbnailDefaultontentURL
        case defaultContentURL
        case dateCreated
        case longitude
        case latitude
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decodeIfPresent(Int.self, forKey: .id) ?? 0
        self.chaptersId = try container.decodeIfPresent(Int.self, forKey: .chaptersId) ?? 0
        self.description = try container.decodeIfPresent(String.self, forKey: .description) ?? ""
        self.title = try container.decodeIfPresent(String.self, forKey: .title) ?? ""
        self.thumbnailDefaultontentURL = try container.decodeIfPresent(String.self, forKey: .thumbnailDefaultontentURL) ?? ""
        self.defaultContentURL = try container.decodeIfPresent(String.self, forKey: .defaultContentURL) ?? ""
        self.dateCreated = try container.decodeIfPresent(Int.self, forKey: .dateCreated)
        self.longitude = try container.decodeIfPresent(Double.self, forKey: .longitude) ?? 0.0
        self.latitude = try container.decodeIfPresent(Double.self, forKey: .latitude) ?? 0.0
    }
}

