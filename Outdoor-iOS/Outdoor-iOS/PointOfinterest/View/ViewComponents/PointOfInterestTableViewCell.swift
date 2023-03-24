//
//  PointOfInterestTableViewCell.swift
//  Outdoor-iOS
//
//  Created by Sagar Sahu on 3/11/23.
//

import UIKit

class PointOfInterestTableViewCell: UITableViewCell {
    
    //MARK: Outlets
    
    @IBOutlet weak var mainView: UIView!
    @IBOutlet weak var interestImageView: UIImageView!
    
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
    
}
