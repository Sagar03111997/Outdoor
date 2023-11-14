//
//  PointOfInterestViewController.swift
//  Outdoor-iOS
//
//  Created by Sagar Sahu on 3/10/23.
//

import UIKit
import ProgressHUD
import CoreData
import Kingfisher

class PointOfInterestViewController: UIViewController, UITextFieldDelegate {
    
    // MARK:- IBOutlets
    @IBOutlet weak var tableViewPointOfInterest: UITableView!
    @IBOutlet weak var mainView: UIView!
    @IBOutlet weak var searchBar: UISearchBar!
    
    // MARK:- Variable Declaration
    var individualChapterData: ChaptersData?
    var chapterId: Int64? = 0
    let networker = PointOfInterestModel.shared
    var pointOfInterest = [PointOfInterestData]()
    var pointOfInterestOffline = [PointOfInterest]()
    let poiContentNetworker = PointOfInterestContentModel.shared
    var contentData = [PointOfInterestContentData]()
    var contentDataOffline = [PointOfInterestContent]()
    var poiContentData = [String: [String]]()
    var images: [String] = []
    var isDictEmpty: Bool = false
    let context = (UIApplication.shared.delegate as! AppDelegate).persistentContainer.viewContext
    
    // MARK: LifeCycle Methods
    override func viewWillAppear(_ animated: Bool) {
        self.navigationItem.title = "Point Of Interest"
        self.navigationBackButton()

    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        if GlobalConstant.isConnectedToInternet() {
            ProgressHUD.show()
            mainView.isHidden = true
            getPointOfInterestData(id: individualChapterData?.id ?? 1)
        } else {
            mainView.isHidden = false
            ProgressHUD.dismiss()
            doInitialSetup()
            loadItems()
        }
    }
    
    func doInitialSetup() {
        setupSearchBar()
        tableViewSetup()
    }
    
    func setupSearchBar() {
        searchBar.delegate = self
        searchBar.barTintColor = UIColor(named: "outdoor-color-background")
        searchBar.searchBarStyle = .minimal
        
        if let searchTextField = searchBar.value(forKey: "searchField") as? UITextField {
            searchTextField.backgroundColor = UIColor(named: "outdoor-color-search-background")
            searchTextField.textColor = UIColor(named: "outdoor-color-title-label")
            searchTextField.layer.cornerRadius = 10
            searchTextField.layer.masksToBounds = true
            
            if let placeholder = searchTextField.placeholder {
                searchTextField.attributedPlaceholder = NSAttributedString(string: placeholder, attributes: [NSAttributedString.Key.foregroundColor: UIColor(named: "outdoor-color-title-label")!])
            }
            
            if let glassIconView = searchTextField.leftView as? UIImageView {
                glassIconView.image = glassIconView.image?.withRenderingMode(UIImage.RenderingMode.alwaysTemplate)
                glassIconView.tintColor = UIColor(named: "outdoor-color-title-label")
            }
        }
    }
    
    
    func tableViewSetup() {
        tableViewPointOfInterest.delegate = self
        tableViewPointOfInterest.dataSource = self
        tableViewPointOfInterest.register(UINib(nibName: "PointOfInterestTableViewCell", bundle: nil), forCellReuseIdentifier: "PointOfInterestTableViewCell")
    }
    
    // MARK: API call
    func getPointOfInterestData(id: Int) {
        networker.getPointOfInterest(id: id, completion: { [weak self] (data, status, error) in
            guard let self = self else { return }

            if let responseError = error {
                DispatchQueue.main.async {
                    ProgressHUD.showError(responseError.localizedDescription)
                }
                return
            }

            if status != nil, let response = data {
                self.cacheImagesAndSaveToCoreData(pointsOfInterest: response) {
                    // Once images are cached and data saved, proceed to update UI
                    DispatchQueue.main.async {
                        ProgressHUD.dismiss()
                        self.tableViewPointOfInterest.isHidden = false
                        self.mainView.isHidden = false
                        self.pointOfInterest = response.filter { $0.chaptersId == self.individualChapterData?.id ?? 1 }
                        self.doInitialSetup()
                        self.tableViewPointOfInterest.reloadData()
                    }
                }
            }
        })
    }

    // MARK: Image Caching and Core Data Saving
    func cacheImagesAndSaveToCoreData(pointsOfInterest: [PointOfInterestData], completion: @escaping () -> Void) {
        let cache = ImageCache.default
        let group = DispatchGroup()

        // Delete old data from Core Data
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
            self.pointOfInterestOffline.append(newItem)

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
            completion()
        }
    }
    
    
    func searchPointOfInterestData(keyword: String) {
        networker.searchPointOfInterest(keyword: keyword, completion: { [weak self] (data, status, error) in
            if let responseError = error {
                debugPrint("error", responseError.localizedDescription)
                return
            }
            if (status != nil) {
                ProgressHUD.dismiss()
                guard let self = self else {return}
                guard let response = data else {return}
                self.pointOfInterest = response
                DispatchQueue.main.async {
                    self.tableViewPointOfInterest.reloadData()
                }
            }
        })
    }
    
    func getPointOfInterestContentData(index: Int) {
        poiContentNetworker.getPointOfInterestContent(completion: { [weak self] (items, status, error) in
            guard let self = self else { return }
            
            if let error = error {
                DispatchQueue.main.async {
                    ProgressHUD.showError(error.localizedDescription)
                }
                return
            }
            
            guard status == true, let items = items else {
                DispatchQueue.main.async {
                    ProgressHUD.showError("Failed to load data")
                }
                return
            }
            
            self.savePOIContentDataToCoreData(poiContentData: items) {
                // Data saved successfully
            }
            
            // Group items by content type
            let groupedItems = Dictionary(grouping: items, by: { $0.contentType })
            
            let images = groupedItems[0]?.map { UrlConstant.allContentStartUrl + $0.contentURL } ?? []
            
            self.cacheImagesSeparately(images: images)
            
            let audios = groupedItems[1]?.map { UrlConstant.allContentStartUrl + $0.contentURL } ?? []
            let videos = groupedItems[2]?.map { UrlConstant.allContentStartUrl + $0.contentURL } ?? []
            
            let downloadGroup = DispatchGroup()
            
            // Download audio files
            for audioUrl in audios {
                // I want to save
                downloadGroup.enter()
                self.downloadAndSaveFile(urlString: audioUrl) { localPath, error in
                    downloadGroup.leave()
                }
            }
            
            // Download video files
            for videoUrl in videos {
                
                downloadGroup.enter()
                self.downloadAndSaveFile(urlString: videoUrl) { localPath, error in
                    downloadGroup.leave()
                }
            }
            
            downloadGroup.notify(queue: .main) {
                // Update the UI after all downloads are complete
//                self.isDictEmpty = images.isEmpty && audios.isEmpty && videos.isEmpty
                ProgressHUD.dismiss()
                // Proceed with any further actions, like navigating to the next view controller
                self.pushNewViewControllerIfNeeded(index: index - 1)
            }
        })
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

        self.savePOIContentItems()
        completion()
    }
    
    func downloadAndSaveFile(urlString: String, retries: Int = 3, completion: @escaping (String?, Error?) -> Void) {
        guard let url = URL(string: urlString) else {
            completion(nil, NSError(domain: "DownloadError", code: -1, userInfo: [NSLocalizedDescriptionKey: "Invalid URL"]))
            return
        }

        let config = URLSessionConfiguration.default
        config.timeoutIntervalForRequest = 120
        config.timeoutIntervalForResource = 300

        let session = URLSession(configuration: config)

        let downloadTask = session.downloadTask(with: url) { (tempLocation, response, error) in
            // Check for error, retry if possible
            if let error = error as NSError? {
                if retries > 0 && (error.code == NSURLErrorTimedOut || error.code == NSURLErrorNetworkConnectionLost) {
                    print("Retrying download for \(urlString), \(retries - 1) retries left.")
                    self.downloadAndSaveFile(urlString: urlString, retries: retries - 1, completion: completion)
                } else {
                    DispatchQueue.main.async {
                        completion(nil, error)
                    }
                }
                return
            }

            // Check for valid download location
            guard let tempLocation = tempLocation else {
                DispatchQueue.main.async {
                    completion(nil, NSError(domain: "DownloadError", code: -1, userInfo: [NSLocalizedDescriptionKey: "Download location is invalid"]))
                }
                return
            }

            do {
                // Move file from temp location to documents directory
                let documentsDirectory = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
                let savedURL = documentsDirectory.appendingPathComponent(response?.suggestedFilename ?? url.lastPathComponent)
                try FileManager.default.moveItem(at: tempLocation, to: savedURL)
                DispatchQueue.main.async {
                    print("Saved Path = \(savedURL.path)")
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

    func pushNewViewControllerIfNeeded(index: Int) {
        let storyboard = UIStoryboard.init(name: "tabBar", bundle: nil)
        guard let vc = storyboard.instantiateViewController(withIdentifier: "TabBarViewController") as? TabBarViewController else {
            ProgressHUD.showError("Something went wrong. Please try again later!")
            return
        }
        
        let data = self.pointOfInterest[index]
        vc.viewControllers?.forEach { viewController in
            switch viewController {
            case let vedioViewController as VedioViewController:
                vedioViewController.pointOfInterestContentTitle = data.title
//                vedioViewController.poiContentData = poiContentData
                
            case let playRecordingViewController as AudioViewController:
                playRecordingViewController.pointOfInterestContentTitle = data.title
//                playRecordingViewController.poiContentData = poiContentData
                
            case let photoViewController as PhotoViewController:
                photoViewController.pointOfInterestContentTitle = data.title
                photoViewController.rowIndex = index + 1
//                photoViewController.imagesUrlArray = self.imagesUrlArray
                
            default:
                break
            }
        }
        
        self.navigationController?.pushViewController(vc, animated: false)
        
    }
    
    
    // MARK: CoreData Methods
    func saveItems() {
        do {
            try context.save()
            print("Saved Successfully")
        } catch {
            print("Error saving context \(error)")
        }
        self.tableViewPointOfInterest.reloadData()
    }
    
    func savePOIContentItems() {
        do {
            try context.save()
            print("Saved Successfully POIContentData")
        } catch {
            print("Error saving context \(error)")
        }
    }
    
    func loadItems(with request: NSFetchRequest<PointOfInterest> = PointOfInterest.fetchRequest()) {
        if let chapterIdValue = chapterId {
            let predicate = NSPredicate(format: "chaptersId == %lld", chapterIdValue)
            request.predicate = predicate
        }

        do {
            pointOfInterestOffline = try context.fetch(request)
        } catch {
            print("Error fetching data from context \(error)")
        }
        self.tableViewPointOfInterest.reloadData()
    }


    
    func deleteAllData(forEntity entityName: String) {
        let fetchRequest: NSFetchRequest<NSFetchRequestResult> = NSFetchRequest(entityName: entityName)
        let deleteRequest = NSBatchDeleteRequest(fetchRequest: fetchRequest)
        
        do {
            try context.execute(deleteRequest)
        } catch {
            print("Error deleting all objects from \(entityName): \(error)")
        }
    }
}

extension PointOfInterestViewController: UITableViewDelegate, UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        
        if GlobalConstant.isConnectedToInternet() {
            return self.pointOfInterest.count
        } else {
            return pointOfInterestOffline.count
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        guard let cell = tableViewPointOfInterest.dequeueReusableCell(withIdentifier: "PointOfInterestTableViewCell", for: indexPath) as? PointOfInterestTableViewCell else {return UITableViewCell()}
        
        if GlobalConstant.isConnectedToInternet() {
            let data = self.pointOfInterest[indexPath.row]
            cell.lblTitle.text = data.title
            if let url = data.thumbnailDefaultontentURL {
                let fullUrl = UrlConstant.allContentStartUrl + "\(url)"
                cell.loadImageFromUrl(url: fullUrl)
                return cell
            }
        } else {
            let data = self.pointOfInterestOffline[indexPath.row]
            cell.lblTitle.text = data.title
            if let url = data.thumbnailDefaultontentURL {
                let fullUrl = UrlConstant.allContentStartUrl + "\(url)"
                cell.loadImageFromUrl(url: fullUrl)
                return cell
            }
        }
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        ProgressHUD.show()
        getPointOfInterestContentData(index: indexPath.row + 1)
    }
    
}

extension PointOfInterestViewController: UISearchBarDelegate {
    
    // Called when the user presses the search button on the keyboard
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        guard let searchText = searchBar.text else {
            return
        }
        
        if searchText == "" {
            // The search text is empty, show an alert
            UtilityMethods.sharedInstance.showSimpleAlertViewWith(alertTitle: "Empty Search", alertMessage: "Please enter the text you want to search.")
        } else {
            // Perform the search
            searchBar.resignFirstResponder()
            if GlobalConstant.isConnectedToInternet() {
                searchPointOfInterestData(keyword: searchText)
            } else {
                let request : NSFetchRequest<PointOfInterest> = PointOfInterest.fetchRequest()
                let predicate = NSPredicate(format: "title CONTAINS[cd] %@", searchText)
                request.sortDescriptors = [NSSortDescriptor(key: "title", ascending: true)]
                loadItems(with: request)
            }
        }
    }
    
    // Called when the text in the search bar changes
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        if searchText.isEmpty {
            // The user cleared the search text
            if GlobalConstant.isConnectedToInternet() {
                ProgressHUD.show()
                tableViewPointOfInterest.isHidden = true
                getPointOfInterestData(id: individualChapterData?.id ?? 1)
            } else {
                loadItems()
            }
            
        }
    }
}

