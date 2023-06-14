////
////  PointOfInterestData.swift
////  Outdoor-iOS
////
////  Created by Sagar Sahu on 4/2/23.
////
//
//import Foundation
//
//// MARK: - WelcomeElement
//
////class PointOfInterestData: Decodable {
////    let id: Int
////    let chapters: ChaptersData?
////    let description: String
////    let thumbnailDefaultontentURL: String
////    let title: String
////    let dateModified, dateCreated: String?
////    let longitude, latitude: Double
////    let defaultContentURL: String
////
////    enum PointOfInterestDatasResponseModelKeys: String, CodingKey {
////        case id
////        case chapters
////        case description
////        case thumbnailDefaultontentURL
////        case title
////        case dateModified
////        case dateCreated
////        case longitude
////        case latitude
////        case defaultContentURL
////    }
////
////    required init(from decoder: Decoder) throws {
////        let container = try decoder.container(keyedBy: PointOfInterestDatasResponseModelKeys.self)
////        id = try container.decodeIfPresent(Int.self, forKey: .id) ?? 0
////        chapters = try container.decodeIfPresent(ChaptersData.self, forKey: .chapters)
////        description = try container.decodeIfPresent(String.self, forKey: .description) ?? ""
////        thumbnailDefaultontentURL = try container.decodeIfPresent(String.self, forKey: .thumbnailDefaultontentURL) ?? ""
////        title = try container.decodeIfPresent(String.self, forKey: .title) ?? ""
////        dateModified = try container.decodeIfPresent(String.self, forKey: .dateModified) ?? ""
////        dateCreated = try container.decodeIfPresent(String.self, forKey: .dateCreated) ?? ""
////        longitude = try container.decodeIfPresent(Double.self, forKey: .description) ?? 0
////        latitude = try container.decodeIfPresent(Double.self, forKey: .latitude) ?? 0
////        defaultContentURL = try container.decodeIfPresent(String.self, forKey: .defaultContentURL) ?? ""
////
////    }
////}
//
//struct PointOfInterestData: Codable {
//    let id: Int
//    let chaptersID: Int
//    //let chapters: Chapters
//    let description: String
//    let thumbnailDefaultontentURL: String
//    let title: String
//    let dateModified, dateCreated: JSONNull?
//    let longitude, latitude: Double
//    let defaultContentURL: String
//}
//
//// MARK: - Chapters
//struct Chapters: Codable {
//    let id: Int
//    let description, title: String
//    let thumbnailImageURL, imageURL: String
//    let dateModified, dateCreated: JSONNull?
//}
//
//typealias PointOfInterest = [PointOfInterestData]
//
//// MARK: - Encode/decode helpers
//
//class JSONNull: Codable, Hashable {
//
//    public static func == (lhs: JSONNull, rhs: JSONNull) -> Bool {
//        return true
//    }
//
//    public var hashValue: Int {
//        return 0
//    }
//
//    public init() {}
//
//    public required init(from decoder: Decoder) throws {
//        let container = try decoder.singleValueContainer()
//        if !container.decodeNil() {
//            throw DecodingError.typeMismatch(JSONNull.self, DecodingError.Context(codingPath: decoder.codingPath, debugDescription: "Wrong type for JSONNull"))
//        }
//    }
//
//    public func encode(to encoder: Encoder) throws {
//        var container = encoder.singleValueContainer()
//        try container.encodeNil()
//    }
//}


import Foundation

struct PointOfInterestData: Decodable {
    var id: Int = 0
    var chaptersID: Int = 0
    var description: String? = ""
    var title: String? = ""
    var thumbnailDefaultontentURL: String? = ""
    var defaultContentURL: String? = ""
    var dateCreated: String?
    var longitude: Double = 0.0
    var latitude: Double = 0.0

    enum ChaptersData: String, CodingKey {
        case id
        case chaptersID
        case description
        case title
        case thumbnailDefaultontentURL
        case defaultContentURL
        case dateCreated
        case longitude
        case latitude
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: ChaptersData.self)
        self.id = try container.decodeIfPresent(Int.self, forKey: .id) ?? 0
        self.chaptersID = try container.decodeIfPresent(Int.self, forKey: .chaptersID) ?? 0
        self.description = try container.decodeIfPresent(String.self, forKey: .description) ?? ""
        self.title = try container.decodeIfPresent(String.self, forKey: .title) ?? ""
        self.thumbnailDefaultontentURL = try container.decodeIfPresent(String.self, forKey: .thumbnailDefaultontentURL) ?? ""
        self.defaultContentURL = try container.decodeIfPresent(String.self, forKey: .defaultContentURL) ?? ""
        self.dateCreated = try container.decodeIfPresent(String.self, forKey: .dateCreated) ?? ""
        self.longitude = try container.decodeIfPresent(Double.self, forKey: .longitude) ?? 0.0
        self.latitude = try container.decodeIfPresent(Double.self, forKey: .latitude) ?? 0.0
    }
    
//    init() {
//        self.id = 0
//        self.description = ""
//        self.title = ""
//        self.thumbnailImageURL = ""
//        self.imageURL = ""
//        self.dateModified = ""
//        self.dateCreated = ""
//
//    }
}



