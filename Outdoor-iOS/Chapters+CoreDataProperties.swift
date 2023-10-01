//
//  Chapters+CoreDataProperties.swift
//  
//
//  Created by Sagar Sahu on 9/17/23.
//
//

import Foundation
import CoreData


extension Chapters {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<Chapters> {
        return NSFetchRequest<Chapters>(entityName: "Chapters")
    }

    @NSManaged public var id: Int32
    @NSManaged public var chapterDescription: String?
    @NSManaged public var title: String?
    @NSManaged public var thumbnailImageURL: String?
    @NSManaged public var imageURL: String?
    @NSManaged public var dateModified: String?
    @NSManaged public var dateCreated: String?

}
