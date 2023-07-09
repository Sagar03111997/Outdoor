//
//  PhotoViewController.swift
//  Outdoor-iOS
//
//  Created by Sagar Sahu on 3/12/23.
//

import UIKit

class PhotoViewController: UIViewController {
    
    @IBOutlet weak var collectionView: UICollectionView!
    
    var poiContentData = [String: String]()
    var imagesUrlArray: [String] = []
    var pointOfInterestContentTitle: String?

    override func viewDidLoad() {
        super.viewDidLoad()

        collectionView.dataSource = self
        collectionView.delegate = self

        let layout = UICollectionViewFlowLayout()
        let spacing: CGFloat = 10
        let itemWidth = (collectionView.bounds.width - (spacing * 3)) / 2
        let itemHeight = itemWidth
        layout.itemSize = CGSize(width: itemWidth, height: itemHeight)
        layout.minimumInteritemSpacing = spacing
        layout.minimumLineSpacing = spacing
        layout.sectionInset = UIEdgeInsets(top: spacing, left: spacing, bottom: spacing, right: spacing)

        if let collectionViewFlowLayout = collectionView.collectionViewLayout as? UICollectionViewFlowLayout {
            collectionViewFlowLayout.sectionInsetReference = .fromSafeArea
        }

        collectionView.collectionViewLayout = layout
    }

}

extension PhotoViewController: UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return imagesUrlArray.count
    }

    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "MovieCollectionViewCell", for: indexPath) as? ImageCollectionViewCell
        cell?.setup(with: imagesUrlArray[indexPath.row])
        return cell ?? UICollectionViewCell()
    }
}

extension PhotoViewController: UICollectionViewDelegate {
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let storyboard = UIStoryboard.init(name: "imageDetail", bundle: nil)
        guard let vc = storyboard.instantiateViewController(withIdentifier: "DetailedImageViewController") as? DetailedImageViewController else { return }
        vc.imageUrl = imagesUrlArray[indexPath.row]
        vc.poiContentTitle = pointOfInterestContentTitle!
        self.navigationController?.pushViewController(vc, animated: false)
    }
}
