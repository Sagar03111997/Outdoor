//
//  PointOfInterestTableViewCell.swift
//  Outdoor-iOS
//
//  Created by Sagar Sahu on 3/11/23.
//

import UIKit
import Kingfisher

class PointOfInterestTableViewCell: UITableViewCell {
    
    //MARK: Outlets
    
    @IBOutlet weak var mainView: UIView!
    @IBOutlet weak var interestImageView: UIImageView!
    @IBOutlet weak var lblTitle: UILabel!
    // MARK: Variable Declaration
    

    override func awakeFromNib() {
        super.awakeFromNib()
        mainView.layer.cornerRadius = 25
        interestImageView.layer.cornerRadius = 25
        interestImageView.layer.borderWidth = 0.2
        mainView.layer.shadowColor = UIColor.black.cgColor
        mainView.layer.shadowOpacity = 0.75
        mainView.layer.shadowOffset = .zero
        mainView.layer.shadowRadius = 1
        
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
    func loadImageFromUrl(url: String) {
        
        let processor = DownsamplingImageProcessor(size: interestImageView.bounds.size)
                     |> RoundCornerImageProcessor(cornerRadius: 20)
        interestImageView.kf.indicatorType = .activity
        self.interestImageView.kf.setImage(with: URL(string: url), placeholder: UIImage(named: "MediaDefaultImg"), options: [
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
