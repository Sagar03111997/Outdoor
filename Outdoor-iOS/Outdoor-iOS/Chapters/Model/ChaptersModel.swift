//
//  ChaptersModel.swift
//  Outdoor-iOS
//
//  Created by Sagar Sahu on 3/29/23.
//

import Foundation

enum NetworkerError: Error {
    case badResponse
    case badStatusCode(Int)
    case badData
    case noCachedData
    case noInternet
}

class ChaptersModel {
    
    static let shared = ChaptersModel()
    private let session: URLSession
    
    init() {
        let config = URLSessionConfiguration.default
        session = URLSession(configuration: config)
    }
    
    func getChapters(completion: @escaping ([ChaptersData]?, _ status: Bool?, _ message: String?, Error?) -> (Void)) {
        
        let connectivity = GlobalConstant.isConnectedToInternet()
        
        if connectivity {
            guard let url = URL(string: UrlConstant.chaptersUrl) else {return}
            
            var request = URLRequest(url: url)
            request.httpMethod = "GET"
            
            let task = session.dataTask(with: request) { (data: Data?, response: URLResponse?, error: Error?) in
                
                if let error = error {
                    DispatchQueue.main.async {
                        completion(nil, false, "", error)
                    }
                    return
                }
                
                guard let httpResponse = response as? HTTPURLResponse else {
                    DispatchQueue.main.async {
                        completion(nil, false, "", NetworkerError.badResponse)
                    }
                    return
                }
                
                guard (200...299).contains(httpResponse.statusCode) else {
                    DispatchQueue.main.async {
                        completion(nil, false, "", NetworkerError.badStatusCode(httpResponse.statusCode))
                    }
                    return
                }
                
                guard let data = data else {
                    DispatchQueue.main.async {
                        completion(nil, false, "", NetworkerError.badData)
                    }
                    return
                }
                
                do {
                    let response = try JSONDecoder().decode([ChaptersData].self, from: data)
                    DispatchQueue.main.async {
                        completion(response, true, "", nil)
                    }
                } catch let error {
                    DispatchQueue.main.async {
                        completion(nil, false, "", error)
                    }
                }
            }
            task.resume()
        } else {
            // Write Code for Could Not Connect to Server
            UtilityMethods.sharedInstance.showSimpleAlertViewWithForInternetConnectivity(alertTitle: "No Internet Connectivity", alertMessage: "Please check your internet connection and try again.")
            completion(nil, false, "", "Please check your internet connection and try again." as? Error)
        }
        
    }
    
    // Chapter's Search API
    
    func searchChapters(keyword: String, completion: @escaping ([ChaptersData]?, _ status: Bool?, _ message: String?, Error?) -> (Void)) {
        
        let connectivity = GlobalConstant.isConnectedToInternet()
        
        if connectivity {
            
            let baseUrl = "\(UrlConstant.chaptersSearchUrl)" + "\(keyword)"
            guard let url = URL(string: baseUrl) else {return}
            
            var request = URLRequest(url: url)
            request.httpMethod = "GET"
            
            let task = session.dataTask(with: request) { (data: Data?, response: URLResponse?, error: Error?) in
                
                if let error = error {
                    DispatchQueue.main.async {
                        completion(nil, false, "", error)
                    }
                    return
                }
                
                guard let httpResponse = response as? HTTPURLResponse else {
                    DispatchQueue.main.async {
                        completion(nil, false, "", NetworkerError.badResponse)
                    }
                    return
                }
                
                guard (200...299).contains(httpResponse.statusCode) else {
                    DispatchQueue.main.async {
                        completion(nil, false, "", NetworkerError.badStatusCode(httpResponse.statusCode))
                    }
                    return
                }
                
                guard let data = data else {
                    DispatchQueue.main.async {
                        completion(nil, false, "", NetworkerError.badData)
                    }
                    return
                }
                
                do {
                    let response = try JSONDecoder().decode([ChaptersData].self, from: data)
                    DispatchQueue.main.async {
                        completion(response, true, "", nil)
                    }
                } catch let error {
                    DispatchQueue.main.async {
                        completion(nil, false, "", error)
                    }
                }
            }
            task.resume()
        } else {
            // Write Code for Could Not Connect to Server
        }
        
    }
    
}

