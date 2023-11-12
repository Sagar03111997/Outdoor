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
        if GlobalConstant.isConnectedToInternet() {
            mainView.isHidden = true
            ProgressHUD.show()
            getChaptersData()
        } else {
            mainView.isHidden = false
            ProgressHUD.dismiss()
            doIntialSsetup()
            loadItems()
        }
    }
    override func viewDidLoad() {
        super.viewDidLoad()

    }
    
    func doIntialSsetup() {
        setupSearchBar()
        tableViewSetup()
        navigationBarSetup()
    }
    
    func setupSearchBar() {
        searchBar.delegate = self
        searchBar.barTintColor = UIColor(named: "outdoor-color-background")
        searchBar.tintColor = UIColor(named: "outdoor-color-title-label")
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
    
    // MARK: Api Calling
    func getChaptersData() {
        networker.getChapters { [weak self] (chaptersData, status, message, error) -> (Void) in
            guard let self = self else { return }

            if let error = error {
                DispatchQueue.main.async {
                    ProgressHUD.showError(error.localizedDescription)
                }
                return
            }
            
            if status != nil, let chapters = chaptersData {
                self.cacheImagesAndSaveToCoreData(chapters: chapters) {
                    // All images are cached and data is saved to Core Data, now update UI in the main thread
                    DispatchQueue.main.async {
                        ProgressHUD.dismiss()
                        self.tableView.isHidden = false
                        self.mainView.isHidden = false
                        self.doIntialSsetup()
                        self.chapters = chapters
                        self.chapterTableView.reloadData()
                    }
                }
            }
        }
    }

    func cacheImagesAndSaveToCoreData(chapters: [ChaptersData], completion: @escaping () -> Void) {
        let cache = ImageCache.default
        let group = DispatchGroup()

        // Delete old data from Core Data
        self.deleteAllData(forEntity: "Chapters")

        chapters.forEach { chapter in
            group.enter() // Enter group for each chapter
            let newItem = Chapters(context: self.context) // Create Core Data object
            newItem.title = chapter.title
            newItem.id = Int64(chapter.id)
            newItem.chapterDescription = chapter.description
            newItem.dateCreated = Int64(chapter.dateCreated ?? 0)
            newItem.dateModified = Int64(chapter.dateModified ?? 0)
            newItem.imageURL = chapter.imageURL
            newItem.thumbnailImageURL = chapter.thumbnailImageURL
            self.chaptersOffline.append(newItem)

            // Cache image if URL is valid
            if let urlString = chapter.imageURL, let url = URL(string: UrlConstant.allContentStartUrl + urlString) {
                KingfisherManager.shared.retrieveImage(with: url) { result in
                    switch result {
                    case .success(let imageResult):
                        cache.store(imageResult.image, forKey: urlString)
                    case .failure(let error):
                        print("Error caching image: \(error.localizedDescription)")
                    }
                    group.leave() // Leave group whether caching is successful or not
                }
            } else {
                print("Invalid URL for image.")
                group.leave() // URL is invalid, leave group
            }
        }

        group.notify(queue: .main) {
            self.saveItems() // Save all items to Core Data after caching images
            completion() // All tasks completed, call completion
        }
    }
    
    // MARK: Api Call with searchText
    
    func searchChapter(text: String) {
        ProgressHUD.show()
        networker.searchChapters(keyword: text, completion: { [weak self] (chaptersData, status, message, error) -> (Void) in
            if let error = error {
                ProgressHUD.showError(error.localizedDescription)
                return
            }
            if (status != nil) {
                self!.tableView.isHidden = false
                ProgressHUD.dismiss()
                
                guard let self = self else {return}
                guard let chapters = chaptersData else {return}
                
                self.chapters = chapters
                DispatchQueue.main.async {
                    self.chapterTableView.reloadData()
                }
            }
            
        })
    }
    
    func performSearch(with searchText: String) {
        // Perform the search operation here
        ProgressHUD.show()
        tableView.isHidden = true
        searchBar.resignFirstResponder()
        searchChapter(text: searchText)
    }
    
    // MARK: Core Data Methods
    
    func saveInCoreDataWith(array: [ChaptersData]) {
        for chapterData in array {
            let newItem = Chapters(context: self.context)
            newItem.title = chapterData.title
            newItem.id = Int64(chapterData.id)
            newItem.chapterDescription = chapterData.description
            newItem.dateCreated = Int64(chapterData.dateCreated ?? 0)
            newItem.dateModified = Int64(chapterData.dateModified ?? 0)
            newItem.imageURL = chapterData.imageURL
            newItem.thumbnailImageURL = chapterData.thumbnailImageURL
            self.chaptersOffline.append(newItem)
            self.saveItems()
        }
    }
    
    func saveItems() {
        do {
            try context.save()
            print("Saved Successfully")
        } catch {
            print("Error saving context \(error)")
        }
        self.chapterTableView.reloadData()
    }
    
    func loadItems(with request: NSFetchRequest<Chapters> = Chapters.fetchRequest()) {
        do {
            chaptersOffline = try context.fetch(request)
        } catch {
            print("Eror fetching data from context \(error)")
        }
        self.chapterTableView.reloadData()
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

extension ChaptersViewController: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if GlobalConstant.isConnectedToInternet() {
            return chapters.count
        } else {
            return chaptersOffline.count
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        guard let cell = chapterTableView.dequeueReusableCell(withIdentifier: "ChaptersTableViewCell", for: indexPath) as? ChaptersTableViewCell else {return UITableViewCell()}
        
        
        if GlobalConstant.isConnectedToInternet() {
            let chapters = chapters[indexPath.row]
            cell.chapterTitle.text = chapters.title
            cell.chapterDesc.text = chapters.description
            if let url = chapters.imageURL {
                let fullUrl = UrlConstant.allContentStartUrl + "\(url)"
                cell.loadImageFromUrl(url: fullUrl)
            }
        } else {
            let chapters = chaptersOffline[indexPath.row]
            cell.chapterTitle.text = chapters.title
            cell.chapterDesc.text = chapters.chapterDescription
            if let url = chapters.imageURL {
                let fullUrl = UrlConstant.allContentStartUrl + "\(url)"
                cell.loadImageFromUrl(url: fullUrl)
            } 
        }
        
        cell.isExpanded = false // or set it based on your data model
        cell.tableView = chapterTableView
        return cell
        
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let storyboard = UIStoryboard.init(name: "pointOfInterest", bundle: nil)
        guard let vc = storyboard.instantiateViewController(withIdentifier: "pointOfInterest") as? PointOfInterestViewController else {return}
        
        // Check for internet connectivity
        if GlobalConstant.isConnectedToInternet() {
            vc.individualChapterData = chapters[indexPath.row]
        } else {
            vc.chapterId = chaptersOffline[indexPath.row].id
        }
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
            if GlobalConstant.isConnectedToInternet() {
                performSearch(with: searchText)
            } else {
                let request : NSFetchRequest<Chapters> = Chapters.fetchRequest()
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
            searchBar.resignFirstResponder()
            if GlobalConstant.isConnectedToInternet() {
                ProgressHUD.show()
                tableView.isHidden = true
                getChaptersData()
            } else {
                loadItems()
            }

        }
    }
}




