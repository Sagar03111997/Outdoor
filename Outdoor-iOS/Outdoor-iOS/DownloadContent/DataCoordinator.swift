//
//  DataCoordinator.swift
//  Outdoor-iOS
//
//  Created by Sagar Sahu on 11/18/23.
//

import Foundation
import Kingfisher

class DataCoordinator {

    let networker: ChaptersModel
    let coreDataManager: CoreDataManager

    init(networker: ChaptersModel, coreDataManager: CoreDataManager) {
        self.networker = networker
        self.coreDataManager = coreDataManager
    }

    func startFetchingData(completion: @escaping (Error?) -> Void) {
        getChaptersData { [weak self] error in
            if let error = error {
                completion(error)
                return
            }

            // Example of calling the next API
            // self?.getNextAPIData(completion: completion)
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

    // Define other methods for additional API calls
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
}
