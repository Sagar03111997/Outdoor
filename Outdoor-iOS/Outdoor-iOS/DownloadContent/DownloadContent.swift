//
//  DataCoordinator.swift
//  Outdoor-iOS
//
//  Created by Sagar Sahu on 11/18/23.
//

import Foundation
import Kingfisher

class DownloadContent {

    let networker: ChaptersModel
    let poiNetworker: PointOfInterestModel
    let coreDataManager: CoreDataManager

    init(networker: ChaptersModel, poiNetworker: PointOfInterestModel, coreDataManager: CoreDataManager) {
        self.networker = networker
        self.poiNetworker = poiNetworker
        self.coreDataManager = coreDataManager
    }

    func startFetchingData(completion: @escaping (Error?) -> Void) {
        getChaptersData { [weak self] error in
            if let error = error {
                completion(error)
                return
            }
            self?.getPointOfInterestData(completion: completion)
        }
    }

    private func getChaptersData(completion: @escaping (Error?) -> Void) {
        networker.getChapters { [weak self] chaptersData, status, _, error in
            if let error = error {
                completion(error)
                return
            }

            guard status == true, let chapters = chaptersData else {
                completion(NetworkerError.badData)
                return
            }
            
            self?.coreDataManager.cacheImagesAndSaveChaptersData(chapters: chapters, completion: completion)
        }
    }

    private func getPointOfInterestData(completion: @escaping (Error?) -> Void) {
        poiNetworker.getPointOfInterest { [weak self] data, status, error in
            if let error = error {
                completion(error)
                return
            }

            guard status == true, let pointsOfInterest = data else {
                completion(NetworkerError.badData)
                return
            }

            self?.coreDataManager.cacheImagesAndSaveToCoreData(pointsOfInterest: pointsOfInterest, completion: { error in
                completion(error)
            })
        }
    }
}


extension CoreDataManager {

    func cacheImagesAndSaveChaptersData(chapters: [ChaptersData], completion: @escaping (Error?) -> Void) {
        let cache = ImageCache.default
        let group = DispatchGroup()

        self.deleteAllData(forEntity: "Chapters")

        chapters.forEach { chapter in
            group.enter()
            let newItem = Chapters(context: self.context)
            newItem.title = chapter.title
            newItem.id = Int64(chapter.id)
            newItem.chapterDescription = chapter.description
            newItem.dateCreated = Int64(chapter.dateCreated ?? 0)
            newItem.dateModified = Int64(chapter.dateModified ?? 0)
            newItem.imageURL = chapter.imageURL
            newItem.thumbnailImageURL = chapter.thumbnailImageURL

            if let urlString = chapter.imageURL, let url = URL(string: UrlConstant.allContentStartUrl + urlString) {
                KingfisherManager.shared.retrieveImage(with: url) { result in
                    switch result {
                    case .success(let imageResult):
                        cache.store(imageResult.image, forKey: urlString)
                    case .failure(let error):
                        print("Error caching image: \(error.localizedDescription)")
                    }
                    group.leave()
                }
            } else {
                print("Invalid URL for image.")
                group.leave()
            }
        }

        group.notify(queue: .main) {
            self.saveItems()
            completion(nil)
        }
    }
    
    func cacheImagesAndSaveToCoreData(pointsOfInterest: [PointOfInterestData], completion: @escaping (Error?) -> Void) {
         let cache = ImageCache.default
         let group = DispatchGroup()

         self.deleteAllData(forEntity: "PointOfInterest")

        pointsOfInterest.forEach { pointOfInterest in
            group.enter()
            let newItem = PointOfInterest(context: self.context)
            newItem.title = pointOfInterest.title
            newItem.id = Int64(pointOfInterest.id)
            newItem.poiDescription = pointOfInterest.description
            newItem.dateCreated = Int64(pointOfInterest.dateCreated ?? 0)
            newItem.chaptersId = Int64(pointOfInterest.chaptersId)
            newItem.thumbnailDefaultontentURL = pointOfInterest.thumbnailDefaultontentURL
            newItem.latitude = pointOfInterest.latitude
            newItem.longitude = pointOfInterest.longitude

            // Cache image if URL is valid
            if let urlString = pointOfInterest.thumbnailDefaultontentURL, let url = URL(string: UrlConstant.allContentStartUrl + urlString) {
                KingfisherManager.shared.retrieveImage(with: url) { result in
                    switch result {
                    case .success(let imageResult):
                        cache.store(imageResult.image, forKey: urlString)
                    case .failure(let error):
                        print("Error caching image: \(error.localizedDescription)")
                    }
                    group.leave()
                }
            } else {
                print("Invalid URL for image.")
                group.leave()
            }
        }

        group.notify(queue: .main) {
            self.saveItems()
            completion(nil)
        }
    }
}
