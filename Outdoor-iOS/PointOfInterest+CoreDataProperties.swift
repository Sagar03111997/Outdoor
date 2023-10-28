//
//  PointOfInterest+CoreDataProperties.swift
//  
//
//  Created by Sagar Sahu on 10/15/23.
//
//

import Foundation
import CoreData


extension PointOfInterest {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<PointOfInterest> {
        return NSFetchRequest<PointOfInterest>(entityName: "PointOfInterest")
    }

    @NSManaged public var id: Int32
    @NSManaged public var chaptersID: Int32
    @NSManaged public var poiDescription: String?
    @NSManaged public var title: String?
    @NSManaged public var thumbnailDefaultontentURL: String?
    @NSManaged public var defaultContentURL: String?
    @NSManaged public var dateCreated: String?
    @NSManaged public var longitude: Double
    @NSManaged public var latitude: Double

}
