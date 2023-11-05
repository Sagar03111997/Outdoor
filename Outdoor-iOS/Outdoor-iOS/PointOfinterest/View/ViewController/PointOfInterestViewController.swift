//
//  PointOfInterestViewController.swift
//  Outdoor-iOS
//
//  Created by Sagar Sahu on 3/10/23.
//

import UIKit
import ProgressHUD
import CoreData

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
    let poiContentNetworker = PointOfInterestContentModel.shared
    var contentData: PointOfInterestContentData?
    var poiContentData = [String: String]()
    var imagesUrlArray: [String] = []
    var isDictEmpty: Bool = false
    let appDelegate = UIApplication.shared.delegate as! AppDelegate
    
    lazy var fetchedhResultController: NSFetchedResultsController<NSFetchRequestResult> = {
        let fetchRequest = NSFetchRequest<NSFetchRequestResult>(entityName: String(describing: PointOfInterest.self))
        // Add sort descriptors here
        fetchRequest.sortDescriptors = [NSSortDescriptor(key: "id", ascending: true)]
        
        let frc = NSFetchedResultsController(fetchRequest: fetchRequest, managedObjectContext: appDelegate.persistentContainer.viewContext, sectionNameKeyPath: nil, cacheName: nil)
        frc.delegate = self
        return frc
    }()
    
    override func viewWillAppear(_ animated: Bool) {
        self.navigationItem.title = "Point Of Interest"
        self.navigationBackButton()
        
        if GlobalConstant.isConnectedToInternet() {
            ProgressHUD.show()
            mainView.isHidden = true
            getPointOfInterestData(id: individualChapterData?.id ?? 1)
        } else {
            mainView.isHidden = false
            ProgressHUD.dismiss()
            doInitialSetup()
            updateTableContent()  // Updated here
        }
    }

    
    override func viewDidLoad() {
        super.viewDidLoad()
    }
    
    func updateTableContent() {
        // The fetchRequest is already set up in your fetchedResultsController, so you don't need to modify it here
        do {
            try self.fetchedhResultController.performFetch()
            if let numberOfObjects = self.fetchedhResultController.sections?[0].numberOfObjects {
                print("COUNT FETCHED FIRST: \(numberOfObjects)")
            } else {
                print("No objects fetched.")
            }
        } catch let error {
            print("ERROR FETCHING DATA: \(error)")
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
            if let responseError = error {
                debugPrint("error", responseError.localizedDescription)
                return
            }
            if (status != nil) {
                ProgressHUD.dismiss()
                self?.tableViewPointOfInterest.isHidden = false
                guard let self = self else {return}
                guard let response = data else {return}
                
                self.clearData()
                self.saveInCoreDataWith(array: response)
                
                self.mainView.isHidden = false
                
                self.pointOfInterest = response
                self.doInitialSetup()
                DispatchQueue.main.async {
                    self.tableViewPointOfInterest.reloadData()
                }
            }
        })
    }
    
    private func clearData() {
        do {
            let context = appDelegate.persistentContainer.viewContext
            let fetchRequest = NSFetchRequest<NSFetchRequestResult>(entityName: String(describing: PointOfInterest.self))
            do {
                let objects  = try context.fetch(fetchRequest) as? [NSManagedObject]
                _ = objects.map{$0.map{context.delete($0)}}
                appDelegate.saveContext()
            } catch let error {
                print("ERROR DELETING : \(error)")
            }
        }
    }
    
    private func saveInCoreDataWith(array: [PointOfInterestData]) {
        let context = appDelegate.persistentContainer.viewContext
        
        for poiData in array {
            if let poiEntity = NSEntityDescription.insertNewObject(forEntityName: "PointOfInterest", into: context) as? PointOfInterest {
                poiEntity.id = Int32(poiData.id)
//                poiEntity.chaptersID = Int32(poiData.chaptersID)
                poiEntity.title = poiData.title
                poiEntity.poiDescription = poiData.description
                poiEntity.thumbnailDefaultontentURL = poiData.thumbnailDefaultontentURL
                poiEntity.defaultContentURL = poiData.defaultContentURL
//                poiEntity.dateCreated = poiData.dateCreated
                poiEntity.longitude = poiData.longitude
                poiEntity.latitude = poiData.latitude
            }
        }
        do {
            // Save the changes after insertion
            try context.save()
            print("Data saved successfully")
        } catch let error {
            print("Error while saving data \(error)")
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
    
    
    func getPointOfInterestContentData(id: Int) {
        poiContentNetworker.getPointOfInterestContent(id: id, completion: { [weak self] (data, status, error) in
            if let responseError = error {
                ProgressHUD.showError(responseError.localizedDescription)
                return
            }
            if (status != nil) {
                guard let self = self else { return }
                guard let response = data else { return }
                self.contentData = response
                
                if let images = self.contentData?.images {
                    for imageUrl in images {
                        let fullUrl = UrlConstant.allContentStartUrl + "\(imageUrl)"
                        self.imagesUrlArray.append(fullUrl)
                    }
                }
                
                if let videos = self.contentData?.videos {
                    for videoUrl in videos {
                        self.poiContentData["videoUrl"] = videoUrl
                    }
                }
                
                if let audios = self.contentData?.audio {
                    for audioUrl in audios {
                        self.poiContentData["audioUrl"] = audioUrl
                    }
                }
                
                if let descriptions = self.contentData?.description {
                    for description in descriptions {
                        self.poiContentData["description"] = description
                    }
                }
                
                DispatchQueue.main.async {
                    self.isDictEmpty = !self.poiContentData.isEmpty
                    ProgressHUD.dismiss()
                    self.pushNewViewControllerIfNeeded(index: id)
                }
            }
        })
    }

    func pushNewViewControllerIfNeeded(index: Int) {
        if isDictEmpty {
            let storyboard = UIStoryboard.init(name: "tabBar", bundle: nil)
            guard let vc = storyboard.instantiateViewController(withIdentifier: "TabBarViewController") as? TabBarViewController else {
                ProgressHUD.showError("Something went wrong. Please try again later!")
                return
            }
            
            if let childViewControllers = vc.viewControllers {
                for childViewController in childViewControllers {
                    if let vedioViewController = childViewController as? VedioViewController {
                        let data = self.pointOfInterest[index]
                        vedioViewController.pointOfInterestContentTitle = data.title
                        vedioViewController.poiContentData = poiContentData
                    } else if let playRecordingViewController = childViewController as? AudioViewController {
                        let data = self.pointOfInterest[index]
                        playRecordingViewController.pointOfInterestContentTitle = data.title
                        playRecordingViewController.poiContentData = poiContentData
                    } else if let photoViewController = childViewController as? PhotoViewController {
                        let data = self.pointOfInterest[index]
                        photoViewController.pointOfInterestContentTitle = data.title
                        photoViewController.imagesUrlArray = self.imagesUrlArray
                    }
                }
            }
            
            self.navigationController?.pushViewController(vc, animated: false)
        }
    }
}

extension PointOfInterestViewController: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        //        return self.pointOfInterest.count
        var rowCount = 0
        if GlobalConstant.isConnectedToInternet() {
            rowCount = self.pointOfInterest.count
        } else {
            if let count = fetchedhResultController.sections?.first?.numberOfObjects {
                rowCount = count
            }
        }
        return rowCount
        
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
            if let poiData = fetchedhResultController.object(at: indexPath) as? PointOfInterest {
                cell.setPhotoCellWith(poiData: poiData)
            }
        }
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        ProgressHUD.show()
        getPointOfInterestContentData(id: indexPath.row + 1)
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
            searchPointOfInterestData(keyword: searchText)
        }

    }
    
    // Called when the text in the search bar changes
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        if searchText.isEmpty {
            // The user cleared the search text
            searchBar.resignFirstResponder()
            ProgressHUD.show()
            tableViewPointOfInterest.isHidden = true
            getPointOfInterestData(id: individualChapterData?.id ?? 1)
        }
    }
}

extension PointOfInterestViewController: NSFetchedResultsControllerDelegate {
    
    func controller(_ controller: NSFetchedResultsController<NSFetchRequestResult>, didChange anObject: Any, at indexPath: IndexPath?, for type: NSFetchedResultsChangeType, newIndexPath: IndexPath?) {
        
        switch type {
        case .insert:
            self.tableViewPointOfInterest.insertRows(at: [newIndexPath!], with: .automatic)
        case .delete:
            self.tableViewPointOfInterest.deleteRows(at: [indexPath!], with: .automatic)
        default:
            break
        }
    }
    
    func controllerDidChangeContent(_ controller: NSFetchedResultsController<NSFetchRequestResult>) {
        self.tableViewPointOfInterest.endUpdates()
    }
    
    func controllerWillChangeContent(_ controller: NSFetchedResultsController<NSFetchRequestResult>) {
        tableViewPointOfInterest.beginUpdates()
    }
}
