//
//  ChaptersViewController.swift
//  Outdoor-iOS
//
//  Created by Sagar Sahu on 2/26/23.
//

import UIKit
import ProgressHUD
import CoreData
import Kingfisher

class ChaptersViewController: UIViewController {
    
    // MARK:- IBOutlets
    @IBOutlet weak var chapterTableView: UITableView!
    @IBOutlet weak var mainView: UIView!
    @IBOutlet weak var tableView: UIView!
    @IBOutlet weak var searchBar: UISearchBar!
    
    // MARK:- Variable Declaration
    var chapters = [ChaptersData]()
    var chaptersOffline = [Chapters]()
    var selectedIndex = -1
    var isCollapse = false
    let networker = ChaptersModel.shared
    let context = (UIApplication.shared.delegate as! AppDelegate).persistentContainer.viewContext
    
    // MARK:- LifeCycle Methods
    override func viewWillAppear(_ animated: Bool) {
        self.navigationItem.title = "Chapters"
        searchBar.resignFirstResponder()
        mainView.isHidden = false
        ProgressHUD.dismiss()
        doIntialSsetup()
        loadItems()
    }
    
    func doIntialSsetup() {
        navigationBarSetup()
        searchBarSetup()
        tableViewSetup()
    }
    
    func searchBarSetup() {
        searchBar.delegate = self
        UtilityMethods.sharedInstance.setupSearchBar(searchBar: searchBar)
    }
    
    
    func tableViewSetup() {
        chapterTableView.delegate = self
        chapterTableView.dataSource = self
        chapterTableView.register(UINib(nibName: "ChaptersTableViewCell", bundle: nil), forCellReuseIdentifier: "ChaptersTableViewCell")
    }
    
    func navigationBarSetup() {
        navigationController?.setNavigationBarHidden(false, animated: true)
        if #available(iOS 15.0, *) {
            let uiBarAppear = UIBarAppearance();
            uiBarAppear.backgroundColor = UIColor(named: "outdoor-color-navigation")
            let uiNavBarAppear = UINavigationBarAppearance(barAppearance: uiBarAppear)
            self.navigationController?.navigationBar.standardAppearance = uiNavBarAppear
            self.navigationController?.navigationBar.scrollEdgeAppearance = uiNavBarAppear
            self.navigationController?.navigationBar.compactAppearance = uiNavBarAppear
            self.navigationController?.navigationBar.compactScrollEdgeAppearance = uiNavBarAppear
        }
        self.navigationBackButton()
    }
    
    // MARK: Core Data Methods
    func loadItems(with request: NSFetchRequest<Chapters> = Chapters.fetchRequest()) {
        self.chaptersOffline = CoreDataManager.shared.loadItems(with: request)
        self.chapterTableView.reloadData()
    }
}

extension ChaptersViewController: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return chaptersOffline.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        guard let cell = chapterTableView.dequeueReusableCell(withIdentifier: "ChaptersTableViewCell", for: indexPath) as? ChaptersTableViewCell else {return UITableViewCell()}
        
        let chapters = chaptersOffline[indexPath.row]
        cell.chapterTitle.text = chapters.title
        cell.chapterDesc.text = chapters.chapterDescription
        if let url = chapters.imageURL {
            let fullUrl = UrlConstant.allContentStartUrl + "\(url)"
            cell.loadImageFromUrl(url: fullUrl)
        }
        cell.isExpanded = false 
        cell.tableView = chapterTableView
        return cell
        
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let storyboard = UIStoryboard.init(name: "pointOfInterest", bundle: nil)
        guard let vc = storyboard.instantiateViewController(withIdentifier: "pointOfInterest") as? PointOfInterestViewController else {return}
        vc.chapterId = chaptersOffline[indexPath.row].id
        self.navigationItem.title = ""
        self.navigationController?.pushViewController(vc, animated: false)
    }
    
}

extension ChaptersViewController: UISearchBarDelegate {
    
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
            let request : NSFetchRequest<Chapters> = Chapters.fetchRequest()
            let predicate = NSPredicate(format: "title CONTAINS[cd] %@", searchText)
            request.sortDescriptors = [NSSortDescriptor(key: "title", ascending: true)]
            loadItems(with: request)
        }
    }
    
    // Called when the text in the search bar changes
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        if searchText.isEmpty {
            // The user cleared the search text
            searchBar.resignFirstResponder()
            loadItems()
        }
    }
}




