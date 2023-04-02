//
//  ChaptersTableViewCell.swift
//  Outdoor-iOS
//
//  Created by Sagar Sahu on 3/7/23.
//

import UIKit
import Kingfisher

class ChaptersTableViewCell: UITableViewCell {

    @IBOutlet weak var contentImage: UIImageView!
    @IBOutlet weak var chapterTitle: UILabel!
    @IBOutlet weak var chapterDesc: UILabel!
    @IBOutlet weak var mainView: UIView!
    @IBOutlet weak var btnReadMore: UIButton!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        mainView.layer.cornerRadius = 25
        contentImage.layer.cornerRadius = 25
        contentImage.layer.borderWidth = 0.2
        mainView.layer.shadowColor = UIColor.black.cgColor
        mainView.layer.shadowOpacity = 0.75
        mainView.layer.shadowOffset = .zero
        mainView.layer.shadowRadius = 1
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
    }
    
    @IBAction func btnReadMoreTapped(_ sender: Any) {
        if self.chapterDesc.numberOfLines == 0 {
            self.chapterDesc.numberOfLines = 3
            self.btnReadMore.titleLabel?.text = "Read more"
        } else {
            self.chapterDesc.numberOfLines = 0
            self.btnReadMore.titleLabel?.text = "Read less"
        }
    }
    
    
    func loadImageFromUrl(url: String) {
        
        let processor = DownsamplingImageProcessor(size: contentImage.bounds.size)
                     |> RoundCornerImageProcessor(cornerRadius: 20)
        contentImage.kf.indicatorType = .activity
        self.contentImage.kf.setImage(with: URL(string: url), placeholder: UIImage(named: "MediaDefaultImg"), options: [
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
