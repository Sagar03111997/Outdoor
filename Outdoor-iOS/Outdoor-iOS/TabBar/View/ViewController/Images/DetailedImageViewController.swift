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
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.navigationBackButton()
        self.title = "Point Of Interest Content"
        loadImageFromUrl(url: "https://i.pinimg.com/736x/f5/81/e1/f581e14da3e1eef98d183dda0fba5ed7.jpg")
        
        descriptionLabel.text = "Offering dozens of accommodation options between Maine and New Jersey, including locations on the Appalachian Trail. From classic campsites to backcountry huts to eco-lodges, AMC ensures that you’ll always have a jumping off point to explore the outdoors. Plus, your stay at any AMC destination supports our mission to promote conservation--grounded in science--and enjoyment of the outdoors."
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
