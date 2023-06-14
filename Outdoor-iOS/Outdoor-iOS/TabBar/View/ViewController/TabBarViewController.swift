//
//  TabBarViewController.swift
//  ShuffleMe
//
//  Created by Sagar Sahu on 11/11/22.
//

import UIKit
import ProgressHUD

class TabBarViewController: UITabBarController {
    
    let networker = PointOfInterestContentModel.shared
    var contentData: PointOfInterestContentData?
    var poiContentData = [String: String]()

    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.title = "Point Of Interest Content"
        self.clearBackButtonTitle()
        ProgressHUD.show()
        getPointOfInterestContentData(id: 1)
    }
    
    
    func getPointOfInterestContentData(id: Int) {
        networker.getPointOfInterestContent(id: id, completion: { [weak self] (data, status, error) in
            if let responseError = error {
                ProgressHUD.showError(responseError.localizedDescription)
                return
            }
            if (status != nil) {
                ProgressHUD.dismiss()
                guard let self = self else {return}
                guard let response = data else {return}
                self.contentData = response
                
                
                if let images = self.contentData?.images {
                    for imageUrl in images {
                        self.poiContentData["imageUrl"] = imageUrl
                        
                    }
                }
                
                if let videos = self.contentData?.videos {
                    for videoUrl in videos {
                        self.poiContentData["videoUrl"] = videoUrl
                        
                        
                    }
                }
                
                if let audios = self.contentData?.audio {
                    for audioUrl in audios {
                        self.poiContentData["audioUrl"] = audioUrl
                    }
                }
                
                if let descriptions = self.contentData?.description {
                    for description in descriptions {
                        self.poiContentData["description"] = description
                    }
                }
                
                print("Dict: \(self.poiContentData)")
                
                

                DispatchQueue.main.async {
                    print("Response: \(type(of: self.contentData) )")
                }
            }
        })
    }
    
    

}
