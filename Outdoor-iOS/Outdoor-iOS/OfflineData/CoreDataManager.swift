//
//  CoreData.swift
//  Outdoor-iOS
//
//  Created by Sagar Sahu on 11/14/23.
//

import Foundation
import UIKit
import CoreData

class CoreDataManager {
    
    //MARK: Shared instance for singleton
    static let shared = CoreDataManager()
    
    //MARK: Reference to Managed Object Context
    let context = (UIApplication.shared.delegate as! AppDelegate).persistentContainer.viewContext
    
    //MARK: Private initializer for singleton
    private init() {}
    
    //MARK: Method to save items
    func saveItems() {
        do {
            try context.save()
            print("Saved Successfully")
        } catch {
            print("Error saving context \(error)")
        }
    }
    
    //MARK: Method to load items
    func loadItems<T: NSManagedObject>(with request: NSFetchRequest<T>, predicate: NSPredicate? = nil) -> [T] {
        request.predicate = predicate
        do {
            let result = try context.fetch(request)
            return result
        } catch {
            print("Error fetching data from context \(error)")
            return []
        }
    }
    
    //MARK: Method to delete all data
    func deleteAllData(forEntity entityName: String) {
        let fetchRequest: NSFetchRequest<NSFetchRequestResult> = NSFetchRequest(entityName: entityName)
        let deleteRequest = NSBatchDeleteRequest(fetchRequest: fetchRequest)
        
        do {
            try context.execute(deleteRequest)
        } catch {
            print("Error deleting all objects from \(entityName): \(error)")
        }
    }
}
