//
//  PhotoViewController.swift
//  Outdoor-iOS
//
//  Created by Sagar Sahu on 3/12/23.
//

import UIKit
import CoreData

class PhotoViewController: UIViewController {
    
    @IBOutlet weak var collectionView: UICollectionView!
    
    var poiContentData = [String: String]()
    var imagesUrlArray: [String] = []
    var pointOfInterestContentTitle: String?
    var rowIndex: Int?
    let context = (UIApplication.shared.delegate as! AppDelegate).persistentContainer.viewContext

    override func viewDidLoad() {
        super.viewDidLoad()
        
        fetchImagesFromCoreData()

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
    
    func fetchImagesFromCoreData() {
        let request: NSFetchRequest<PointOfInterestContent> = PointOfInterestContent.fetchRequest()

        // Assuming 'rowIndex' holds the relevant PointOfInterest ID
        if let poiID = rowIndex {
            let predicate = NSPredicate(format: "pointOfInterestsId == %lld AND contentType == 0", Int64(poiID))
            request.predicate = predicate
        }

        do {
            let result = try context.fetch(request)
            imagesUrlArray = result.compactMap { $0.contentURL }
        } catch {
            print("Error fetching image data from context: \(error)")
        }

        // Reload your collection view to display the images
        collectionView.reloadData()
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
