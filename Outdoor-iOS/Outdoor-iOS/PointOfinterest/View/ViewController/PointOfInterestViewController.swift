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
    let networker = PointOfInterestModel.shared
    var pointOfInterest: PointOfInterest?
    
    // MARK:- Variable Declaration
    
    override func viewDidLoad() {
        super.viewDidLoad()
        doIntialSsetup()
        getPointOfInterestData(id: individualChapterData?.id ?? 1)
    }
    
    override func viewWillAppear(_ animated: Bool) {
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
        let storyboard = UIStoryboard.init(name: "tabBar", bundle: nil)
        guard let vc = storyboard.instantiateViewController(withIdentifier: "TabBarViewController") as? TabBarViewController else {return}
        guard let navigationController = UIApplication.shared.windows.first?.rootViewController as? UINavigationController else { return }
        self.navigationItem.title = ""
        navigationController.pushViewController(vc, animated: false)
        
        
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
