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
    
    // MARK:- Variable Declaration
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.navigationItem.title = "Point Of Interest"
        doIntialSsetup()
    }
    
    func doIntialSsetup() {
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

