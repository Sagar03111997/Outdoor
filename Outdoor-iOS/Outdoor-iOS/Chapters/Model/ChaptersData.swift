//
//  ChaptersData.swift
//  Outdoor-iOS
//
//  Created by Sagar Sahu on 3/24/23.
//

import Foundation
import Alamofire

struct ChaptersData: Decodable {
    var id: Int? = 0
    var description: String? = ""
    var title: String? = ""
    var thumbnailImageURL: String? = ""
    var imageURL: String? = ""
    var dateModified: String?
    var dateCreated: String?

    enum ChaptersData: String, CodingKey {
        case id
        case description
        case title
        case thumbnailImageURL
        case imageURL
        case dateModified
        case dateCreated
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: ChaptersData.self)
        self.id = try container.decodeIfPresent(Int.self, forKey: .id) ?? 0
        self.description = try container.decodeIfPresent(String.self, forKey: .description) ?? ""
        self.title = try container.decodeIfPresent(String.self, forKey: .title) ?? ""
        self.thumbnailImageURL = try container.decodeIfPresent(String.self, forKey: .thumbnailImageURL) ?? ""
        self.imageURL = try container.decodeIfPresent(String.self, forKey: .imageURL) ?? ""
        self.dateModified = try container.decodeIfPresent(String.self, forKey: .dateModified) ?? ""
        self.dateCreated = try container.decodeIfPresent(String.self, forKey: .dateCreated) ?? ""
    }
    
    init() {
        self.id = 0
        self.description = ""
        self.title = ""
        self.thumbnailImageURL = ""
        self.imageURL = ""
        self.dateModified = ""
        self.dateCreated = ""

    }
}
