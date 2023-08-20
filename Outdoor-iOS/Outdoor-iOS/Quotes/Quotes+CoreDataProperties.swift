//
//  Quotes+CoreDataProperties.swift
//  
//
//  Created by Sagar Sahu on 8/20/23.
//
//

import Foundation
import CoreData


extension Quotes {

    @nonobjc public class func fetchRequest() -> NSFetchRequest<Quotes> {
        return NSFetchRequest<Quotes>(entityName: "Quotes")
    }

    @NSManaged public var author: String?
    @NSManaged public var quote: String?

}
