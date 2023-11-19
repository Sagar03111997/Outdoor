//
//  DataCoordinator.swift
//  Outdoor-iOS
//
//  Created by Sagar Sahu on 11/18/23.
//

import Foundation
import Kingfisher
import CoreData

class DownloadContent {
    
    let networker: ChaptersModel
    let poiNetworker: PointOfInterestModel
    let poiContentNetworker: PointOfInterestContentModel
    let coreDataManager: CoreDataManager
    
    init(networker: ChaptersModel, poiNetworker: PointOfInterestModel, poiContentNetworker: PointOfInterestContentModel, coreDataManager: CoreDataManager) {
        self.networker = networker
        self.poiNetworker = poiNetworker
        self.poiContentNetworker = poiContentNetworker
        self.coreDataManager = coreDataManager
    }
    
    func startFetchingData(completion: @escaping (Error?) -> Void) {
        getChaptersData { [weak self] error in
            if let error = error {
                completion(error)
                return
            }
            
            self?.getPointOfInterestData { error in
                if let error = error {
                    completion(error)
                    return
                }
                
                self?.getPointOfInterestContentData(completion: completion)
            }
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
    
    private func getPointOfInterestContentData(completion: @escaping (Error?) -> Void) {
        poiContentNetworker.getPointOfInterestContent(completion: { [weak self] (items, status, error) in
            guard let self = self else { return }
            
            if let error = error {
                DispatchQueue.main.async {
//                    ProgressHUD.showError(error.localizedDescription)
                }
                return
            }
            
            guard status == true, let items = items else {
                DispatchQueue.main.async {
//                    ProgressHUD.showError("Failed to load data")
                }
                return
            }
            
            self.coreDataManager.savePOIContentDataToCoreData(poiContentData: items) {
                // Data saved successfully
            }
            
            // Group items by content type
            let groupedItems = Dictionary(grouping: items, by: { $0.contentType })
            
            let images = groupedItems[0]?.map { UrlConstant.allContentStartUrl + $0.contentURL } ?? []
            self.coreDataManager.cacheImagesSeparately(images: images)
            
            let audios = groupedItems[1]?.map { $0.contentURL } ?? []
            let videos = groupedItems[2]?.map { $0.contentURL } ?? []
            
            let downloadGroup = DispatchGroup()
            
            // Download and save audio files
            for (index, audioUrl) in audios.enumerated() {
                downloadGroup.enter()
                self.coreDataManager.downloadAndSaveFile(urlString: audioUrl, poiId: Int64(index), contentType: 1) { localPath, error in
                    downloadGroup.leave()
                }
            }
            
            // Download and save video files
            for (index, videoUrl) in videos.enumerated() {
                downloadGroup.enter()
                self.coreDataManager.downloadAndSaveFile(urlString: videoUrl, poiId: Int64(index), contentType: 2) { localPath, error in
                    downloadGroup.leave()
                }
            }
            
            downloadGroup.notify(queue: .main) {
                // Call completion when all downloads are finished
                completion(nil)
            }
        })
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
    
    func savePOIContentDataToCoreData(poiContentData: [PointOfInterestContentData], completion: @escaping () -> Void) {
        // Delete old data from Core Data
        self.deleteAllData(forEntity: "PointOfInterestContent")
        
        for contentData in poiContentData {
            let newItem = PointOfInterestContent(context: self.context)
            newItem.id = Int64(contentData.id)
            newItem.contentType = Int64(contentData.contentType)
            newItem.contentURL = "http://146.115.2.17:8080" + contentData.contentURL.trimmingCharacters(in: .whitespacesAndNewlines)
            newItem.pointOfInterestsId = Int64(contentData.pointOfInterestsId)
            newItem.thumbnailContentURL = contentData.thumbnailContentURL
        }
        
        self.saveItems()
        completion()
    }
    
    func downloadAndSaveFile(urlString: String, poiId: Int64, contentType: Int, retries: Int = 3, completion: @escaping (String?, Error?) -> Void) {
        guard let url = URL(string: "http://146.115.2.17:8080" + urlString.trimmingCharacters(in: .whitespacesAndNewlines)) else {
            completion(nil, NSError(domain: "DownloadError", code: -1, userInfo: [NSLocalizedDescriptionKey: "Invalid URL"]))
            return
        }

        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 120
        config.timeoutIntervalForResource = 300

        let session = URLSession(configuration: config)

        let downloadTask = session.downloadTask(with: url) { (tempLocation, response, error) in
            if let error = error as NSError? {
                if retries > 0 && (error.code == NSURLErrorTimedOut || error.code == NSURLErrorNetworkConnectionLost) {
                    print("Retrying download for \(urlString), \(retries - 1) retries left.")
                    
                    // Introduce a 5-second delay before retrying
                    DispatchQueue.main.asyncAfter(deadline: .now() + 5) {
                        self.downloadAndSaveFile(urlString: urlString, poiId: poiId, contentType: contentType, retries: retries - 1, completion: completion)
                    }
                } else {
                    DispatchQueue.main.async {
                        completion(nil, error)
                    }
                }
                return
            }

            guard let tempLocation = tempLocation else {
                DispatchQueue.main.async {
                    completion(nil, NSError(domain: "DownloadError", code: -1, userInfo: [NSLocalizedDescriptionKey: "Download location is invalid"]))
                }
                return
            }

            do {
                let documentsDirectory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
                let savedURL = documentsDirectory.appendingPathComponent(response?.suggestedFilename ?? url.lastPathComponent)
                try FileManager.default.moveItem(at: tempLocation, to: savedURL)
                DispatchQueue.main.async {
                    self.updatePOIContentInCoreData(poiId: poiId, contentType: contentType, localPath: savedURL.path)
                    print("File saved at - \(savedURL.path)")
                    completion(savedURL.path, nil)
                }
            } catch {
                DispatchQueue.main.async {
                    completion(nil, error)
                }
            }
        }

        downloadTask.resume()
    }
    
    func updatePOIContentInCoreData(poiId: Int64, contentType: Int, localPath: String) {
        let request: NSFetchRequest<PointOfInterestContent> = PointOfInterestContent.fetchRequest()
        request.predicate = NSPredicate(format: "pointOfInterestsId == %lld AND contentType == %d", poiId, contentType)
        
        do {
            let results = try context.fetch(request)
            if let poiContent = results.first {
                if contentType == 1 {
                    poiContent.localAudioPath = localPath
                } else if contentType == 2 {
                    poiContent.localVideoPath = localPath
                }
                
                try context.save()
            }
        } catch {
            print("Error updating POI content in Core Data: \(error)")
        }
    }
    
    func cacheImagesSeparately(images: [String]) {
        let group = DispatchGroup()
        
        for imageUrl in images {
            group.enter()
            if let url = URL(string: "http://146.115.2.17:8080" + imageUrl.trimmingCharacters(in: .whitespacesAndNewlines)) {
                KingfisherManager.shared.retrieveImage(with: url) { result in
                    switch result {
                    case .success(let imageResult):
                        ImageCache.default.store(imageResult.image, forKey: imageUrl)
                    case .failure(let error):
                        print("Error caching image: \(error.localizedDescription)")
                    }
                    group.leave()
                }
            } else {
                group.leave()
            }
        }
        
        group.notify(queue: .main) {
            // Actions to perform after all images have been cached
        }
    }

}
