//
//  ChaptersViewController.swift
//  Outdoor-iOS
//
//  Created by Sagar Sahu on 2/26/23.
//

import UIKit
import ProgressHUD
import CoreData

class ChaptersViewController: UIViewController {
    
    // MARK:- IBOutlets
    @IBOutlet weak var chapterTableView: UITableView!
    @IBOutlet weak var mainView: UIView!
    @IBOutlet weak var tableView: UIView!
    @IBOutlet weak var searchBar: UISearchBar!
    
    // MARK:- Variable Declaration
    var chapters = [ChaptersData]()
    var selectedIndex = -1
    var isCollapse = false
    let networker = ChaptersModel.shared
    let appDelegate = UIApplication.shared.delegate as! AppDelegate
    
    lazy var fetchedhResultController: NSFetchedResultsController<NSFetchRequestResult> = {
        let fetchRequest = NSFetchRequest<NSFetchRequestResult>(entityName: String(describing: Chapters.self))
        // Add sort descriptors here
        fetchRequest.sortDescriptors = [NSSortDescriptor(key: "id", ascending: true)]
        
        let frc = NSFetchedResultsController(fetchRequest: fetchRequest, managedObjectContext: appDelegate.persistentContainer.viewContext, sectionNameKeyPath: nil, cacheName: nil)
        frc.delegate = self
        return frc
    }()

    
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
            updateTableContent()
        }
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
    }
    
    func updateTableContent() {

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
            if let error = error {
                ProgressHUD.showError(error.localizedDescription)
                return
            }
            if (status != nil) {
                ProgressHUD.dismiss()
                self!.tableView.isHidden = false
                
                guard let self = self else {return}
                guard let chapters = chaptersData else {return}
                
                self.clearData()
                self.saveInCoreDataWith(array: chapters)
                
                self.mainView.isHidden = false
                self.doIntialSsetup()
                self.chapters = chapters
                
                DispatchQueue.main.async {
                    self.chapterTableView.reloadData()
                }
            }
        }
    }
    
    private func clearData() {
        do {
            let context = appDelegate.persistentContainer.viewContext
            let fetchRequest = NSFetchRequest<NSFetchRequestResult>(entityName: String(describing: Chapters.self))
            do {
                let objects  = try context.fetch(fetchRequest) as? [NSManagedObject]
                _ = objects.map{$0.map{context.delete($0)}}
                appDelegate.saveContext()
            } catch let error {
                print("ERROR DELETING : \(error)")
            }
        }
    }
    
    private func saveInCoreDataWith(array: [ChaptersData]) {
        let context = appDelegate.persistentContainer.viewContext
        
        for chapterData in array {
            if let chapterEntity = NSEntityDescription.insertNewObject(forEntityName: "Chapters", into: context) as? Chapters {
                chapterEntity.id = Int32(chapterData.id)
                chapterEntity.title = chapterData.title
                chapterEntity.chapterDescription = chapterData.description
                chapterEntity.thumbnailImageURL = chapterData.thumbnailImageURL
                chapterEntity.imageURL = chapterData.imageURL
//                chapterEntity.dateModified = chapterData.dateModified
//                chapterEntity.dateCreated = chapterData.dateCreated
            }
        }
        do {
            try context.save() // Save the changes after insertion
        } catch let error {
            print("Error while saving data \(error)")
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
}

extension ChaptersViewController: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        var rowCount = 0
        if GlobalConstant.isConnectedToInternet() {
            rowCount = chapters.count
        } else {
            if let count = fetchedhResultController.sections?.first?.numberOfObjects {
                rowCount = count
            }
        }
        return rowCount

    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        guard let cell = chapterTableView.dequeueReusableCell(withIdentifier: "ChaptersTableViewCell", for: indexPath) as? ChaptersTableViewCell else {return UITableViewCell()}
        
        
        if GlobalConstant.isConnectedToInternet() {
            let chapters = chapters[indexPath.row]
            cell.chapterTitle.text = chapters.title
            cell.chapterDesc.text = chapters.description
            if let url = chapters.imageURL {
                cell.loadImageFromUrl(url: url)
            }
        } else {
            if let chapters = fetchedhResultController.object(at: indexPath) as? Chapters {
                cell.setPhotoCellWith(chapters: chapters)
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
            if let chapters = fetchedhResultController.object(at: indexPath) as? Chapters {
                vc.chapterId = chapters.id
            }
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
            performSearch(with: searchText)
        }
    }
    
    // Called when the text in the search bar changes
    func searchBar(_ searchBar: UISearchBar, textDidChange searchText: String) {
        if searchText.isEmpty {
            // The user cleared the search text
            searchBar.resignFirstResponder()
            ProgressHUD.show()
            tableView.isHidden = true
            getChaptersData()
        }
    }
}

extension ChaptersViewController: NSFetchedResultsControllerDelegate {
    
    func controller(_ controller: NSFetchedResultsController<NSFetchRequestResult>, didChange anObject: Any, at indexPath: IndexPath?, for type: NSFetchedResultsChangeType, newIndexPath: IndexPath?) {
        
        switch type {
        case .insert:
            self.chapterTableView.insertRows(at: [newIndexPath!], with: .automatic)
        case .delete:
            self.chapterTableView.deleteRows(at: [indexPath!], with: .automatic)
        default:
            break
        }
    }
    
    func controllerDidChangeContent(_ controller: NSFetchedResultsController<NSFetchRequestResult>) {
        self.chapterTableView.endUpdates()
    }
    
    func controllerWillChangeContent(_ controller: NSFetchedResultsController<NSFetchRequestResult>) {
        chapterTableView.beginUpdates()
    }
}




