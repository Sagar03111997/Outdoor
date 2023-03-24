//
//  ChaptersTableViewCell.swift
//  Outdoor-iOS
//
//  Created by Sagar Sahu on 3/7/23.
//

import UIKit

class ChaptersTableViewCell: UITableViewCell {

    @IBOutlet weak var ContentView: UIView!
    @IBOutlet weak var contentImage: UIImageView!
    
    @IBOutlet weak var chapterTitle: UILabel!
    @IBOutlet weak var chapterDesc: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
//        ContentView.layer.cornerRadius = 25
//        contentImage.layer.cornerRadius = 25
        ContentView.layer.shadowColor = UIColor.black.cgColor
        ContentView.layer.shadowOpacity = 0.75
        ContentView.layer.shadowOffset = .zero
        ContentView.layer.shadowRadius = 1
        contentImage.layer.cornerRadius = 25
        
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

    }
    
}
