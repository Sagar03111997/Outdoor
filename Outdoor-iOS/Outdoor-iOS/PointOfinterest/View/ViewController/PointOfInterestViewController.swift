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
        mainView.isHidden = false
        ProgressHUD.dismiss()
        doInitialSetup()
        loadItems()
    }
    
    func doInitialSetup() {
        tableViewSetup()
        searchBarSetup()
    }
    
    func tableViewSetup() {
        tableViewPointOfInterest.delegate = self
        tableViewPointOfInterest.dataSource = self
        tableViewPointOfInterest.register(UINib(nibName: "PointOfInterestTableViewCell", bundle: nil), forCellReuseIdentifier: "PointOfInterestTableViewCell")
    }
    
    func searchBarSetup() {
        searchBar.delegate = self
        UtilityMethods.sharedInstance.setupSearchBar(searchBar: searchBar)
    }
    
    func pushNewViewControllerIfNeeded(index: Int) {
        let storyboard = UIStoryboard.init(name: "tabBar", bundle: nil)
        guard let vc = storyboard.instantiateViewController(withIdentifier: "TabBarViewController") as? TabBarViewController else {
            ProgressHUD.showError("Something went wrong. Please try again later!")
            return
        }
        
        vc.viewControllers?.forEach { viewController in
            switch viewController {
            case let videoViewController as VedioViewController:
                videoViewController.pointOfInterestId = Int64(index)
                
            case let audioViewController as AudioViewController:
                audioViewController.pointOfInterestId = Int64(index)
                
            case let photoViewController as PhotoViewController:
                photoViewController.rowIndex = index
                
            default:
                break
            }
        }
        
        self.navigationController?.pushViewController(vc, animated: false)
    }
    
    
    // MARK: CoreData Methods
    
    func loadItems() {
        let request: NSFetchRequest<PointOfInterest> = PointOfInterest.fetchRequest()
        if let chapterIdValue = chapterId {
            let predicate = NSPredicate(format: "chaptersId == %lld", chapterIdValue)
            pointOfInterestOffline = CoreDataManager.shared.loadItems(with: request, predicate: predicate)
        } else {
            pointOfInterestOffline = CoreDataManager.shared.loadItems(with: request)
        }
        self.tableViewPointOfInterest.reloadData()
    }
    
}

extension PointOfInterestViewController: UITableViewDelegate, UITableViewDataSource {
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return pointOfInterestOffline.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        guard let cell = tableViewPointOfInterest.dequeueReusableCell(withIdentifier: "PointOfInterestTableViewCell", for: indexPath) as? PointOfInterestTableViewCell else {return UITableViewCell()}
        
        let data = self.pointOfInterestOffline[indexPath.row]
        cell.lblTitle.text = data.title
        if let url = data.thumbnailDefaultontentURL {
            let fullUrl = UrlConstant.allContentStartUrl + "\(url)"
            cell.loadImageFromUrl(url: fullUrl)
            return cell
        }
        
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        pushNewViewControllerIfNeeded(index: indexPath.row + 1)
    }
    
}

extension PointOfInterestViewController: UISearchBarDelegate {
    
    // Called when the user presses the search button on the keyboard
    func searchBarSearchButtonClicked(_ searchBar: UISearchBar) {
        guard let searchText = searchBar.text else {
            return
        }
        
        if searchText.isEmpty {
            UtilityMethods.sharedInstance.showSimpleAlertViewWith(alertTitle: "Empty Search", alertMessage: "Please enter the text you want to search.")
        } else {
            searchBar.resignFirstResponder()
            let predicate = NSPredicate(format: "title CONTAINS[cd] %@", searchText)
            pointOfInterestOffline = CoreDataManager.shared.loadItems(with: PointOfInterest.fetchRequest(), predicate: predicate)
            tableViewPointOfInterest.reloadData()
        }
    }
    
    // Called when the text in the search bar changes
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        if searchText.isEmpty {
            searchBar.resignFirstResponder()
            pointOfInterestOffline = CoreDataManager.shared.loadItems(with: PointOfInterest.fetchRequest())
            tableViewPointOfInterest.reloadData()
        }
    }
    
}

