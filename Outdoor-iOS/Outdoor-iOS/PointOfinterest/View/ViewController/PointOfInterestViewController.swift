//
//  PointOfInterestViewController.swift
//  Outdoor-iOS
//
//  Created by Sagar Sahu on 3/10/23.
//

import UIKit

class PointOfInterestViewController: UIViewController, UITextFieldDelegate {
    
    // MARK:- IBOutlets
    
    @IBOutlet weak var TableViewPointOfInterest: UITableView!
    @IBOutlet weak var btnSearch: UIButton!
    @IBOutlet weak var txtFieldSearchPOI: UITextField!
    
    // MARK:- Variable Declaration
    var individualChapterData: ChaptersData?
    let networker = PointOfInterestModel.shared
    var pointOfInterest: PointOfInterest?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        doIntialSsetup()
        getPointOfInterestData(id: individualChapterData?.id ?? 1)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        txtFieldSearchPOI.delegate = self
        navigationBarSetup()
    }
    
    func navigationBarSetup() {
        self.navigationItem.title = "Point Of Interest"
        // Set the tint color of the Back button in the navigation bar
        navigationItem.backBarButtonItem?.tintColor = UIColor.red
    }
    
    
    func doIntialSsetup() {
        let backButton = UIBarButtonItem()
        backButton.title = ""
        self.navigationController?.navigationBar.topItem?.backBarButtonItem = backButton
        tableViewSetup()
        let placeholderText = "Search for new knowledge!"
        let attributes = [
            NSAttributedString.Key.foregroundColor: ColorConstant.MainThemeColorConstants.textFieldSearchColor
        ]
        txtFieldSearchPOI.attributedPlaceholder = NSAttributedString(string: placeholderText, attributes: attributes)
        btnSearch.setTitle("", for: .normal)
        btnSearch.setImage(UIImage(named: "SearchBar"), for: .normal)
        self.clearBackButtonTitle()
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
                guard let self = self else {return}
                guard let response = data else {return}
                self.pointOfInterest = response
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
    }
}

extension PointOfInterestViewController: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.pointOfInterest?.count ?? 0
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        guard let cell = TableViewPointOfInterest.dequeueReusableCell(withIdentifier: "PointOfInterestTableViewCell", for: indexPath) as? PointOfInterestTableViewCell else {return UITableViewCell()}
        let data = self.pointOfInterest?[indexPath.row]
        cell.lblTitle.text = data?.title
        if let url = data?.thumbnailDefaultontentURL {
            cell.loadImageFromUrl(url: url)
            return cell
        }
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
//        let storyboard = UIStoryboard.init(name: "tabBar", bundle: nil)
//        guard let vc = storyboard.instantiateViewController(withIdentifier: "TabBarViewController") as? TabBarViewController else {return}
//        guard let navigationController = UIApplication.shared.windows.first?.rootViewController as? UINavigationController else { return }
//        self.navigationItem.title = ""
//        navigationController.pushViewController(vc, animated: false)
        
        let storyboard = UIStoryboard.init(name: "tabBar", bundle: nil)
        guard let vc = storyboard.instantiateViewController(withIdentifier: "TabBarViewController") as? TabBarViewController else {return}
        self.navigationController?.pushViewController(vc, animated: false)
        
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

//for scene in UIApplication.shared.connectedScenes {
//    if let windowScene = scene as? UIWindowScene {
//        let windows = windowScene.windows
//        let storyboard = UIStoryboard.init(name: "tabBar", bundle: nil)
//        guard let vc = storyboard.instantiateViewController(withIdentifier: "TabBarViewController") as? TabBarViewController else {return}
//        guard let navigationController = windows.first?.rootViewController as? UINavigationController else { return }
//        self.navigationItem.title = ""
//        navigationController.pushViewController(vc, animated: false)
//    }
//}
