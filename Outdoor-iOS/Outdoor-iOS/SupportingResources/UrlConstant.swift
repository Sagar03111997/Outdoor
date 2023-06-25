//
//  UrlConstant.swift
//  Outdoor-iOS
//
//  Created by Sagar Sahu on 3/24/23.
//

import Foundation

class UrlConstant {
    
    static var baseUrl = "http://146.115.2.17:8080/OutdoorsApi"
    
    static var allContentStartUrl = "http://146.115.2.17:8080/"
    
    static var quotessUrl =  "\(baseUrl)/api/quotes/random"

    static var chaptersUrl =  "\(baseUrl)/api/chapters"
    
    static var chaptersSearchUrl =  "\(baseUrl)/api/chapters/search/"
    
    static var poiUrl =  "\(baseUrl)/point-of-interests/bychapterid/"
    
    static var poiSearchUrl =  "\(baseUrl)/point-of-interests/search/"
    
    static var poiContentUrl =  "\(baseUrl)/point-of-interest-contents/bypoiid/"

    
}
