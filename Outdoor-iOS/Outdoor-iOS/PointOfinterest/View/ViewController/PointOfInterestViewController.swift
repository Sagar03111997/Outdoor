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
    @IBOutlet weak var TableViewPointOfInterest: UITableView!
    @IBOutlet weak var btnSearch: UIButton!
    @IBOutlet weak var txtFieldSearchPOI: UITextField!
    @IBOutlet weak var mainView: UIView!
    
    // MARK:- Variable Declaration
    var individualChapterData: ChaptersData?
    let networker = PointOfInterestModel.shared
    var pointOfInterest = [PointOfInterestData]()
    let poiContentNetworker = PointOfInterestContentModel.shared
    var contentData: PointOfInterestContentData?
    var poiContentData = [String: String]()
    var isDictEmpty: Bool = false
    
    override func viewDidLoad() {
        super.viewDidLoad()
        mainView.isHidden = true
        ProgressHUD.show()
        getPointOfInterestData(id: individualChapterData?.id ?? 1)
    }
    
    func navigationBarSetup() {
        let backButton = UIBarButtonItem()
        backButton.title = ""
        self.navigationController?.navigationBar.topItem?.backBarButtonItem = backButton
        self.navigationItem.title = "Point Of Interest"
        self.clearBackButtonTitle()
    }
    
    func doInitialSetup() {
        tableViewSetup()
        navigationBarSetup()
        textFieldSetup()
    }
    
    func textFieldSetup() {
        let placeholderText = "Search for new knowledge!"
        let attributes = [
            NSAttributedString.Key.foregroundColor: ColorConstant.MainThemeColorConstants.blackColorConstant
        ]
        txtFieldSearchPOI.delegate = self
        txtFieldSearchPOI.attributedPlaceholder = NSAttributedString(string: placeholderText, attributes: attributes)
        btnSearch.setTitle("", for: .normal)
        btnSearch.setImage(UIImage(named: "SearchBar"), for: .normal)
    }
    
    func tableViewSetup() {
        TableViewPointOfInterest.delegate = self
        TableViewPointOfInterest.dataSource = self
        TableViewPointOfInterest.register(UINib(nibName: "PointOfInterestTableViewCell", bundle: nil), forCellReuseIdentifier: "PointOfInterestTableViewCell")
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
                self!.mainView.isHidden = false
                guard let self = self else {return}
                guard let response = data else {return}
                self.pointOfInterest = response
                self.doInitialSetup()
                DispatchQueue.main.async {
                    self.TableViewPointOfInterest.reloadData()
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
                    self.TableViewPointOfInterest.reloadData()
                }
            }
        })
    }
    
    @IBAction func btnSearchTapped(_ sender: Any) {
        btnSearch.titleLabel?.text = ""
        btnSearch.titleLabel?.textColor = .none
        guard let text = txtFieldSearchPOI.text else {return}
        searchPointOfInterestData(keyword: text)
        ProgressHUD.show()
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
                        self.poiContentData["imageUrl"] = imageUrl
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
                    } else if let playRecordingViewController = childViewController as? PlayRecordingViewController {
                        playRecordingViewController.poiContentData = poiContentData
                    } else if let audioViewController = childViewController as? AudioViewController {
                        audioViewController.poiContentData = poiContentData
                    } else if let detailedImageViewController = childViewController as? DetailedImageViewController {
                        detailedImageViewController.poiContentData = poiContentData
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
        
        guard let cell = TableViewPointOfInterest.dequeueReusableCell(withIdentifier: "PointOfInterestTableViewCell", for: indexPath) as? PointOfInterestTableViewCell else {return UITableViewCell()}
        let data = self.pointOfInterest[indexPath.row]
        cell.lblTitle.text = data.title
        if let url = data.thumbnailDefaultontentURL {
            cell.loadImageFromUrl(url: url)
            return cell
        }
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        ProgressHUD.show()
        getPointOfInterestContentData(id: indexPath.row + 1)
    }

}

extension PointOfInterestViewController: UITextViewDelegate {
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        // Dismiss the keyboard or perform other actions
        textField.resignFirstResponder()
        return true
    }
    
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        let currentText = txtFieldSearchPOI.text ?? ""
        let newText = (currentText as NSString).replacingCharacters(in: range, with: string)
        
        // Check if the new text is empty
        if newText.isEmpty {
            btnSearch.titleLabel?.text = ""
            getPointOfInterestData(id: individualChapterData?.id ?? 1)
        }
        
        return true
    }
    
    
}
