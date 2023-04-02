//
//  PointOfInterestData.swift
//  Outdoor-iOS
//
//  Created by Sagar Sahu on 4/2/23.
//

import Foundation

// MARK: - WelcomeElement

//class PointOfInterestData: Decodable {
//    let id: Int
//    let chapters: ChaptersData?
//    let description: String
//    let thumbnailDefaultontentURL: String
//    let title: String
//    let dateModified, dateCreated: String?
//    let longitude, latitude: Double
//    let defaultContentURL: String
//
//    enum PointOfInterestDatasResponseModelKeys: String, CodingKey {
//        case id
//        case chapters
//        case description
//        case thumbnailDefaultontentURL
//        case title
//        case dateModified
//        case dateCreated
//        case longitude
//        case latitude
//        case defaultContentURL
//    }
//
//    required init(from decoder: Decoder) throws {
//        let container = try decoder.container(keyedBy: PointOfInterestDatasResponseModelKeys.self)
//        id = try container.decodeIfPresent(Int.self, forKey: .id) ?? 0
//        chapters = try container.decodeIfPresent(ChaptersData.self, forKey: .chapters)
//        description = try container.decodeIfPresent(String.self, forKey: .description) ?? ""
//        thumbnailDefaultontentURL = try container.decodeIfPresent(String.self, forKey: .thumbnailDefaultontentURL) ?? ""
//        title = try container.decodeIfPresent(String.self, forKey: .title) ?? ""
//        dateModified = try container.decodeIfPresent(String.self, forKey: .dateModified) ?? ""
//        dateCreated = try container.decodeIfPresent(String.self, forKey: .dateCreated) ?? ""
//        longitude = try container.decodeIfPresent(Double.self, forKey: .description) ?? 0
//        latitude = try container.decodeIfPresent(Double.self, forKey: .latitude) ?? 0
//        defaultContentURL = try container.decodeIfPresent(String.self, forKey: .defaultContentURL) ?? ""
//
//    }
//}

struct PointOfInterestData: Codable {
    let id: Int
    let chapters: Chapters
    let description: String
    let thumbnailDefaultontentURL: String
    let title: String
    let dateModified, dateCreated: JSONNull?
    let longitude, latitude: Double
    let defaultContentURL: String
}

// MARK: - Chapters
struct Chapters: Codable {
    let id: Int
    let description, title: String
    let thumbnailImageURL, imageURL: String
    let dateModified, dateCreated: JSONNull?
}

typealias PointOfInterest = [PointOfInterestData]

// MARK: - Encode/decode helpers

class JSONNull: Codable, Hashable {

    public static func == (lhs: JSONNull, rhs: JSONNull) -> Bool {
        return true
    }

    public var hashValue: Int {
        return 0
    }

    public init() {}

    public required init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        if !container.decodeNil() {
            throw DecodingError.typeMismatch(JSONNull.self, DecodingError.Context(codingPath: decoder.codingPath, debugDescription: "Wrong type for JSONNull"))
        }
    }

    public func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        try container.encodeNil()
    }
}
