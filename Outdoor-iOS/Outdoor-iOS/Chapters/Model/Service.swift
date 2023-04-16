//
//  Service.swift
//  Outdoor-iOS
//
//  Created by Sagar Sahu on 3/24/23.
//

//import Foundation
//import Alamofire

class Service {
//    //http://localhost:8000/api/chapters
//    
//    fileprivate var baseUrl = ""
//    typealias chaptersCallBack = (_ countries:[ChaptersData]?, _ status: Bool, _ message:String) -> Void
//    
//    var callBack: chaptersCallBack?
//    
//    init(baseUrl: String) {
//        self.baseUrl = baseUrl
//    }
//    
//    // MARK:
//    
//    func getAllCountryNameFrom(endPoint:String) {
//        AF.request(self.baseUrl + endPoint, method: .get, parameters: nil, encoding: URLEncoding.default, headers: nil, interceptor: nil).response { (responseData) in
//            
//            guard let data = responseData.data else {
//                self.callBack?(nil, false, "")
//                return
//                
//            }
//            do {
//                let chapterData = try JSONDecoder().decode([ChaptersData].self, from: data)
//                self.callBack?(chapterData, true, "")
//                
//            } catch {
//                self.callBack?(nil, false, error.localizedDescription)
//            }
//
//            
//        }
//    }
//    
//    func completionHandler(callBack: @escaping chaptersCallBack) {
//        self.callBack = callBack
//    }
}
