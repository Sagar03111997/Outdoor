//
//  PointOfInterestModel.swift
//  Outdoor-iOS
//
//  Created by Sagar Sahu on 4/2/23.
//

import Foundation

class PointOfInterestModel {
    
    static let shared = PointOfInterestModel()
    private let session: URLSession
    
    init() {
        let config = URLSessionConfiguration.default
        session = URLSession(configuration: config)
    }
    
    func getPointOfInterest(id: Int, completion: @escaping ([PointOfInterestData]?, _ status: Bool?, Error?) -> (Void)) {
        
        let connectivity = GlobalConstant.isConnectedToInternet()
        
        if connectivity {
            let baseUrl = "\(UrlConstant.poiUrl)" + "\(id)"
            guard let url = URL(string: "http://146.115.2.17:8080/OutdoorsApi/point-of-interests") else {return}
            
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
                    let response = try JSONDecoder().decode([PointOfInterestData].self, from: data)
                    DispatchQueue.main.async {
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
    
    // Point of Interest Search API
    
    func searchPointOfInterest(keyword: String, completion: @escaping ([PointOfInterestData]?, _ status: Bool?, Error?) -> (Void)) {
        
        let connectivity = GlobalConstant.isConnectedToInternet()
        
        if connectivity {
            let baseUrl = "\(UrlConstant.poiSearchUrl)" + "\(keyword)"
            guard let url = URL(string: baseUrl) else {return}
            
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
                    let response = try JSONDecoder().decode([PointOfInterestData].self, from: data)
                    DispatchQueue.main.async {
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
}
