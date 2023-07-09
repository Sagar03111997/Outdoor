//
//  PointOfInterestViewController.swift
//  Outdoor-iOS
//
//  Created by Sagar Sahu on 3/10/23.
//

import UIKit
import ProgressHUD

class PointOfInterestViewController: UIViewController, UITextFieldDelegate {
    
    // MARK:- IBOutlets
    @IBOutlet weak var tableViewPointOfInterest: UITableView!
    @IBOutlet weak var mainView: UIView!
    @IBOutlet weak var searchBar: UISearchBar!
    
    // MARK:- Variable Declaration
    var individualChapterData: ChaptersData?
    let networker = PointOfInterestModel.shared
    var pointOfInterest = [PointOfInterestData]()
    let poiContentNetworker = PointOfInterestContentModel.shared
    var contentData: PointOfInterestContentData?
    var poiContentData = [String: String]()
    var imagesUrlArray: [String] = []
    var isDictEmpty: Bool = false
    
    override func viewWillAppear(_ animated: Bool) {
        ProgressHUD.show()
        mainView.isHidden = true
        getPointOfInterestData(id: individualChapterData?.id ?? 1)
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()

    }
    
    func doInitialSetup() {
        setupSearchBar()
        navigationBarSetup()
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
    
    func navigationBarSetup() {
        let backButton = UIBarButtonItem()
        backButton.title = ""
        self.navigationController?.navigationBar.topItem?.backBarButtonItem = backButton
        self.navigationItem.title = "Point Of Interest"
        self.navigationBackButton()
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
                self!.mainView.isHidden = false
                guard let self = self else {return}
                guard let response = data else {return}
                self.pointOfInterest = response
                self.doInitialSetup()
                DispatchQueue.main.async {
                    self.tableViewPointOfInterest.reloadData()
                }
            }
        })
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
        return self.pointOfInterest.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        guard let cell = tableViewPointOfInterest.dequeueReusableCell(withIdentifier: "PointOfInterestTableViewCell", for: indexPath) as? PointOfInterestTableViewCell else {return UITableViewCell()}
        let data = self.pointOfInterest[indexPath.row]
        cell.lblTitle.text = data.title
        if let url = data.thumbnailDefaultontentURL {
            var fullUrl = UrlConstant.allContentStartUrl + "\(url)"
            cell.loadImageFromUrl(url: fullUrl)
            return cell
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

