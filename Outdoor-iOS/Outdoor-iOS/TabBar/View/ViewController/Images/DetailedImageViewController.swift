//
//  DetailedImageViewController.swift
//  Outdoor-iOS
//
//  Created by Sagar Sahu on 6/4/23.
//

import UIKit
import Kingfisher

class DetailedImageViewController: UIViewController {
    
    @IBOutlet weak var lblHeading: UILabel!
    @IBOutlet weak var detailImageView: UIImageView!
    @IBOutlet weak var descriptionLabel: UILabel!
    
    var poiContentData = [String: String]()
    var imageUrl = ""
    var poiContentTitle = ""
    var imageDescription = ""
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.navigationBackButton()
        self.title = "Point Of Interest Content"
        loadImageFromUrl(url: imageUrl)
        lblHeading.text = poiContentTitle
        
        descriptionLabel.text = "Offering dozens of accommodation options between Maine and New Jersey, including locations on the Appalachian Trail. From classic campsites to backcountry huts to eco-lodges, AMC ensures that you’ll always have a jumping off point to explore the outdoors. Plus, your stay at any AMC destination supports our mission to promote conservation--grounded in science--and enjoyment of the outdoors. Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris nisi ut aliquip ex ea commodo consequat. Duis aute irure dolor in reprehenderit in voluptate velit esse cillum dolore eu fugiat nulla pariatur. Excepteur sint occaecat cupidatat non proident, sunt in culpa qui officia deserunt mollit anim id est laborum.Lorem ipsum dolor sit amet, consectetur adipiscing elit, sed do eiusmod tempor incididunt ut labore et dolore magna aliqua. Ut enim ad minim veniam, quis nostrud exercitation ullamco laboris nisi ut aliquip ex ea commodo consequat. Duis aute irure dolor in reprehenderit in voluptate velit esse cillum dolore eu fugiat nulla pariatur. Excepteur sint occaecat cupidatat non proident, sunt in culpa qui officia deserunt mollit anim id est laborum."
    }
    
    func loadImageFromUrl(url: String) {
        
        let processor = DownsamplingImageProcessor(size: detailImageView.bounds.size)
                     |> RoundCornerImageProcessor(cornerRadius: 10)
        detailImageView.kf.indicatorType = .activity
        self.detailImageView.kf.setImage(with: URL(string: url), placeholder: UIImage(named: "MediaDefaultImg"), options: [
            .processor(processor),
            .scaleFactor(UIScreen.main.scale),
            .transition(.fade(1)),
            .cacheOriginalImage
        ], progressBlock: nil) { (result) in
            DispatchQueue.main.async {
                switch result {
                case .success(let imageResult):
                    debugPrint("image sucess", imageResult.image)
                case .failure(let error):
                    debugPrint("Error", error.localizedDescription)
                }
            }
        }
        
        
    }

}
