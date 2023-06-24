//
//  ChaptersViewController.swift
//  Outdoor-iOS
//
//  Created by Sagar Sahu on 2/26/23.
//

import UIKit
import ProgressHUD

class ChaptersViewController: UIViewController, UITextFieldDelegate {
    
    // MARK:- IBOutlets
    @IBOutlet weak var chapterTableView: UITableView!
    @IBOutlet weak var btnSearch: UIButton!
    @IBOutlet weak var txtFieldSearchChapter: UITextField!
    @IBOutlet weak var mainView: UIView!
    @IBOutlet weak var tableView: UIView!
    
    
    // MARK:- Variable Declaration
    var chapters = [ChaptersData]()
    var selectedIndex = -1
    var isCollapse = false
    let networker = ChaptersModel.shared
    
    
    override func viewWillAppear(_ animated: Bool) {
        self.navigationItem.title = "Chapters"
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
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
        self.clearBackButtonTitle()
        mainView.isHidden = true
        ProgressHUD.show()
        getChaptersData()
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
                guard let self = self else {return}
                guard let chapters = chaptersData else {return}
                self.mainView.isHidden = false
                self.doIntialSsetup()
                self.chapters = chapters
                DispatchQueue.main.async {
                    self.chapterTableView.reloadData()
                }
            }
            
        }
        
    }
    
    func doIntialSsetup() {
        txtFieldSearchChapter.delegate = self
        chapterTableView.delegate = self
        chapterTableView.dataSource = self
        chapterTableView.register(UINib(nibName: "ChaptersTableViewCell", bundle: nil), forCellReuseIdentifier: "ChaptersTableViewCell")
        chapterTableView.rowHeight = UITableView.automaticDimension
        chapterTableView.estimatedRowHeight = 500
        
        let placeholderText = "Search for new knowledge!"
        let attributes = [
            NSAttributedString.Key.foregroundColor: ColorConstant.MainThemeColorConstants.blackColorConstant
        ]
        
        txtFieldSearchChapter.attributedPlaceholder = NSAttributedString(string: placeholderText, attributes: attributes)
        btnSearch.setTitle("", for: .normal)
        btnSearch.setImage(UIImage(named: "SearchBar"), for: .normal)
        btnSearch.titleLabel?.textColor = .none
        
    }
    

    func searchChapter(text: String) {
        ProgressHUD.show()
        networker.searchChapters(keyword: text, completion: { [weak self] (chaptersData, status, message, error) -> (Void) in
            if let error = error {
                ProgressHUD.showError(error.localizedDescription)
                return
            }
            if (status != nil) {
                ProgressHUD.dismiss()
                guard let self = self else {return}
                guard let chapters = chaptersData else {return}
                self.tableView.isHidden = false
                self.chapters = chapters
                DispatchQueue.main.async {
                    self.chapterTableView.reloadData()
                }
            }
            
        })
        
    }
    
    @IBAction func btnSearchTapped(_ sender: Any) {
        btnSearch.titleLabel?.text = ""
        btnSearch.titleLabel?.textColor = .none
        guard let text = txtFieldSearchChapter.text else {return}
        tableView.isHidden = true
        searchChapter(text: text)
        
    }
    
}

extension ChaptersViewController: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return chapters.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        guard let cell = chapterTableView.dequeueReusableCell(withIdentifier: "ChaptersTableViewCell", for: indexPath) as? ChaptersTableViewCell else {return UITableViewCell()}
        
        let chapters = chapters[indexPath.row]
        cell.chapterTitle.text = chapters.title
        cell.chapterDesc.text = chapters.description
        if let url = chapters.imageURL {
            cell.loadImageFromUrl(url: url)
        }
        cell.isExpanded = false // or set it based on your data model
        cell.tableView = chapterTableView
        return cell
        
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let storyboard = UIStoryboard.init(name: "pointOfInterest", bundle: nil)
        guard let vc = storyboard.instantiateViewController(withIdentifier: "pointOfInterest") as? PointOfInterestViewController else {return}
        vc.individualChapterData = chapters[indexPath.row]
        self.navigationItem.title = ""
        self.navigationController?.pushViewController(vc, animated: false)
    }
    
}

extension ChaptersViewController: UITextViewDelegate {
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        // Dismiss the keyboard or perform other actions
        textField.resignFirstResponder()
        return true
    }
    
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        let currentText = txtFieldSearchChapter.text ?? ""
        let newText = (currentText as NSString).replacingCharacters(in: range, with: string)
        
        // Check if the new text is empty
        if newText.isEmpty {
            getChaptersData()
        }
        
        return true
    }
    

}

