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
    
    weak var tableView: UITableView?
    
    override func awakeFromNib() {
        super.awakeFromNib()
        mainView.layer.cornerRadius = 25
        contentImage.layer.cornerRadius = 25
        contentImage.layer.borderWidth = 0.2
        mainView.layer.shadowColor = UIColor.black.cgColor
        mainView.layer.shadowOpacity = 0.75
        mainView.layer.shadowOffset = .zero
        mainView.layer.shadowRadius = 1
        btnReadMore.addTarget(self, action: #selector(showMoreButtonTapped), for: .touchUpInside)
    }
    
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
    }
    
    var isExpanded = false {
        didSet {
            btnReadMore.setTitle(isExpanded ? "Show Less" : "Show More", for: .normal)
            chapterDesc.numberOfLines = isExpanded ? 0 : 4
        }
    }
    
    
    @objc private func showMoreButtonTapped() {
        isExpanded.toggle()
        tableView?.beginUpdates()
        tableView?.endUpdates()
    }
    
    //    @IBAction func btnReadMoreTapped(_ sender: Any) {
    //        if self.chapterDesc.numberOfLines == 0 {
    //            self.chapterDesc.numberOfLines = 3
    //            self.btnReadMore.titleLabel?.text = "Read more"
    //        } else {
    //            self.chapterDesc.numberOfLines = 0
    //            self.btnReadMore.titleLabel?.text = "Read less"
    //        }
    //    }
    
    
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
