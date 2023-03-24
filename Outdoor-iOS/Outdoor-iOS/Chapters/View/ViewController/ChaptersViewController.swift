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
    
    override func viewDidLoad() {
        super.viewDidLoad()
        doIntialSsetup()
    }
    
    func doIntialSsetup() {
        chapterTableView.delegate = self
        chapterTableView.dataSource = self
        chapterTableView.register(UINib(nibName: "ChaptersTableViewCell", bundle: nil), forCellReuseIdentifier: "ChaptersTableViewCell")
        
    }
    
    override func viewWillAppear(_ animated: Bool) {
        self.navigationItem.title = "Chapters"
    }
    
}

extension ChaptersViewController: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 10
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        guard let cell = chapterTableView.dequeueReusableCell(withIdentifier: "ChaptersTableViewCell", for: indexPath) as? ChaptersTableViewCell else {return UITableViewCell()}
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
