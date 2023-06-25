//
//  MovieCollectionViewCell.swift
//  CollectionViews
//
//  Created by Emmanuel Okwara on 28/06/2020.
//  Copyright © 2020 Macco. All rights reserved.
//

import UIKit
import Kingfisher

class ImageCollectionViewCell: UICollectionViewCell {
    
    @IBOutlet weak var imageView: UIImageView!
    
    func setup(with url: String) {
        loadImageFromUrl(url: url)
    }
    
    func loadImageFromUrl(url: String) {
        let processor = DownsamplingImageProcessor(size: imageView.bounds.size)
        |> RoundCornerImageProcessor(cornerRadius: 0)
        
        imageView.contentMode = .scaleToFill
        imageView.kf.indicatorType = .activity
        imageView.kf.setImage(with: URL(string: url), placeholder: UIImage(named: "MediaDefaultImg"), options: [
            .processor(processor),
            .scaleFactor(UIScreen.main.scale),
            .transition(.fade(1)),
            .cacheOriginalImage
        ]) { result in
            DispatchQueue.main.async {
                switch result {
                case .success(let imageResult):
                    debugPrint("Image success", imageResult.image)
                case .failure(let error):
                    debugPrint("Error", error.localizedDescription)
                }
            }
        }
    }
}







