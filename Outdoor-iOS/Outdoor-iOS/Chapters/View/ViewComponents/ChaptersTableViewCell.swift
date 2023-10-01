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
            chapterDesc.numberOfLines = isExpanded ? 0 : 2
        }
    }
    
    @objc private func showMoreButtonTapped() {
        isExpanded.toggle()
        tableView?.beginUpdates()
        tableView?.endUpdates()
        
        // Update the isExpanded property of the cell in the table view
        if let indexPath = tableView?.indexPath(for: self) {
            if let cell = tableView?.cellForRow(at: indexPath) as? ChaptersTableViewCell {
                cell.isExpanded = isExpanded
            }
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
    
    func setPhotoCellWith(chapters: Chapters) {
        DispatchQueue.main.async {
            self.chapterTitle.text = chapters.title
            self.chapterDesc.text = chapters.chapterDescription
            if let url = chapters.imageURL, let imageURL = URL(string: url) {
                // Use Kingfisher to load the image
                let processor = DownsamplingImageProcessor(size: self.contentImage.bounds.size)
                    |> RoundCornerImageProcessor(cornerRadius: 20)
                self.contentImage.kf.indicatorType = .activity
                self.contentImage.kf.setImage(
                    with: imageURL,
                    placeholder: UIImage(named: "placeholder"),
                    options: [
                        .processor(processor),
                        .scaleFactor(UIScreen.main.scale),
                        .transition(.fade(1)),
                        .cacheOriginalImage
                    ]
                )
            }
        }
    }

    
}
