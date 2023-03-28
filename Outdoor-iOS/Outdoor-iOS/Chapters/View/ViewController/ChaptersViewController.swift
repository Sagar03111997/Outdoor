//
//  ChaptersViewController.swift
//  Outdoor-iOS
//
//  Created by Sagar Sahu on 2/26/23.
//

import UIKit

class ChaptersViewController: UIViewController {
    
    // MARK:- IBOutlets
    @IBOutlet weak var chapterTableView: UITableView!
    
    // MARK:- Variable Declaration
    var chapters = [ChaptersData]()
    
    override func viewWillAppear(_ animated: Bool) {
        self.navigationItem.title = "Chapters"
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        doIntialSsetup()
        getChaptersData()
    }
    
    func doIntialSsetup() {
        chapterTableView.delegate = self
        chapterTableView.dataSource = self
        chapterTableView.register(UINib(nibName: "ChaptersTableViewCell", bundle: nil), forCellReuseIdentifier: "ChaptersTableViewCell")
        
    }
    
    // MARK: Api Calling
    func getChaptersData() {
        let service = Service(baseUrl: "http://localhost:8000/api/")
        service.getAllCountryNameFrom(endPoint: "chapters")
        service.completionHandler { [weak self] (chaptersData, status, message) in
            if status {
                guard let self = self else {return}
                guard let chapters = chaptersData else {return}
                self.chapters = chapters
                self.chapterTableView.reloadData()
            }
        }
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
        return cell
        
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let storyboard = UIStoryboard.init(name: "pointOfInterest", bundle: nil)
        let controller = storyboard.instantiateViewController(withIdentifier: "pointOfInterest")
        guard let navigationController = UIApplication.shared.windows.first?.rootViewController as? UINavigationController else { return }
        self.navigationItem.title = ""
        navigationController.pushViewController(controller, animated: false)
    }
    
}
