//
//  PointOfInterestContentModel.swift
//  Outdoor-iOS
//
//  Created by Sagar Sahu on 6/4/23.
//

import Foundation

class PointOfInterestContentModel {
    
    static let shared = PointOfInterestContentModel()
    
    private let session: URLSession
    
    init() {
        let config = URLSessionConfiguration.default
        session = URLSession(configuration: config)
    }
    
    func getPointOfInterestContent( completion: @escaping ([PointOfInterestContentData]?, _ status: Bool?, Error?) -> Void) {
        let connectivity = GlobalConstant.isConnectedToInternet()
        
        if connectivity {
            guard let url = URL(string: "http://146.115.2.17:8080/OutdoorsApi/point-of-interest-contents") else {
                return
            }
            
            var request = URLRequest(url: url)
            request.httpMethod = "GET"
            
            let task = session.dataTask(with: request) { (data, response, error) in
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
                    let items = try JSONDecoder().decode([PointOfInterestContentData].self, from: data)
//                    print("Successfully decoded items: \(items)")
                    DispatchQueue.main.async {
                        completion(items, true, nil)
                    }
                } catch let decodeError {
                    DispatchQueue.main.async {
                        completion(nil, false, decodeError)
                    }
                }
            }
            task.resume()
        } else {
            // Handle the no connectivity case
            UtilityMethods.sharedInstance.showSimpleAlertViewWith(alertTitle: "No Internet Connectivity", alertMessage: "Please check your internet connection and try again.")
        }
    }

    
}
