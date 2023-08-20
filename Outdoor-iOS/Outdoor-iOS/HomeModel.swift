//
//  HomeModel.swift
//  Outdoor-iOS
//
//  Created by Sagar Sahu on 4/2/23.
//

import Foundation
import CoreData
import UIKit

class HomeModel {
    
    static let shared = HomeModel()
    
    private let session: URLSession
    
    init() {
        let config = URLSessionConfiguration.default
        session = URLSession(configuration: config)
    }
    
    func getRandomQuote(completion: @escaping (HomeData?, _ status: Bool?, Error?) -> (Void)) {
        
        let connectivity = GlobalConstant.isConnectedToInternet()
        
        if connectivity {
            guard let url = URL(string: UrlConstant.quotessUrl) else {return}
            
            var request = URLRequest(url: url)
            request.httpMethod = "GET"
            
            let task = session.dataTask(with: request) { (data: Data?, response: URLResponse?, error: Error?) in
                
                if let error = error {
                    DispatchQueue.main.async {
                        completion(nil, false, error)
                    }
                    return
                }
                
                guard let httpResponse = response as? HTTPURLResponse else {
                    DispatchQueue.main.async {
                        completion(nil, false, NetworkerError.badResponse)
                    }
                    return
                }
                
                guard (200...299).contains(httpResponse.statusCode) else {
                    DispatchQueue.main.async {
                        completion(nil, false, NetworkerError.badStatusCode(httpResponse.statusCode))
                    }
                    return
                }
                
                guard let data = data else {
                    DispatchQueue.main.async {
                        completion(nil, false, NetworkerError.badData)
                    }
                    return
                }
                
                do {
                    let response = try JSONDecoder().decode(HomeData.self, from: data)
                    DispatchQueue.main.async {
                        if let quote = response as? HomeData {
                            self.saveQuoteToCoreData(quote.quote, quote.author)
                        }
                        completion(response, true, nil)
                    }
                } catch let error {
                    DispatchQueue.main.async {
                        completion(nil, false, error)
                    }
                }
            }
            task.resume()
        } else {
            // Write Code for Could Not Connect to Server
            UtilityMethods.sharedInstance.showSimpleAlertViewWith(alertTitle: "No Internet Connectivity", alertMessage: "Please check your internet connection and try again.")
        }

    }
    
    func saveQuoteToCoreData(_ quote: String, _ author: String) {
            guard let appDelegate = UIApplication.shared.delegate as? AppDelegate else {
                return
            }
            
            let context = appDelegate.persistentContainer.viewContext
            let entity = NSEntityDescription.entity(forEntityName: "Quotes", in: context)!
            let quoteObject = NSManagedObject(entity: entity, insertInto: context)
            
            quoteObject.setValue(quote, forKeyPath: "quote")
            quoteObject.setValue(author, forKeyPath: "author")
            
            do {
                try context.save()
            } catch let error as NSError {
                print("Could not save. \(error), \(error.userInfo)")
            }
        }
    
}


