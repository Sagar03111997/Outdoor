//
//  PointOfInterestViewController.swift
//  Outdoor-iOS
//
//  Created by Sagar Sahu on 3/10/23.
//

import UIKit

class PointOfInterestViewController: UIViewController {
    
    // MARK:- IBOutlets
    
    @IBOutlet weak var TableViewPointOfInterest: UITableView!
    var individualChapterData: ChaptersData?
    
    
    // MARK:- Variable Declaration
    
    override func viewDidLoad() {
        super.viewDidLoad()
        doIntialSsetup()
        print("Chapters data", individualChapterData)
    }
    
    override func viewWillAppear(_ animated: Bool) {
        navigationBarSetup()
    }
    
    func navigationBarSetup() {
        self.navigationItem.title = "Point Of Interest"
        // Set the tint color of the Back button in the navigation bar
        navigationItem.backBarButtonItem?.tintColor = UIColor.red

//        self.navigationItem.leftBarButtonItem = UIBarButtonItem(image: UIImage(named: "Back Button"), style: .plain, target: self, action: #selector(navigationButtonTapped))
        
    }
        
    
//    @objc func navigationButtonTapped() {
//        self.navigationController?.popViewController(animated: true)
//    }
    
    
    func doIntialSsetup() {
        let backButton = UIBarButtonItem()
        backButton.title = ""
        self.navigationController?.navigationBar.topItem?.backBarButtonItem = backButton
        tableViewSetup()
    }
    
    
    func tableViewSetup() {
        TableViewPointOfInterest.delegate = self
        TableViewPointOfInterest.dataSource = self
        TableViewPointOfInterest.register(UINib(nibName: "PointOfInterestTableViewCell", bundle: nil), forCellReuseIdentifier: "PointOfInterestTableViewCell")
    }
    
}

extension PointOfInterestViewController: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 10
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        guard let cell = TableViewPointOfInterest.dequeueReusableCell(withIdentifier: "PointOfInterestTableViewCell", for: indexPath) as? PointOfInterestTableViewCell else {return UITableViewCell()}
        return cell
        
        
    }
    
    
}

