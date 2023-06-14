//
//  ViewController.swift
//  Outdoor-iOS
//
//  Created by Sagar Sahu on 2/12/23.
//

import UIKit

class ViewController: UIViewController {
    
    @IBOutlet weak var btnExplore: UIButton!
    @IBOutlet weak var lblQuote: UILabel!
    @IBOutlet weak var lblAuthorName: UILabel!
    
    let networker = HomeModel.shared
    var homeData: HomeData?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        initialSetup()
    }
    
    override func viewWillAppear(_ animated: Bool) {
        getQuote()
    }
    
    func initialSetup() {
        btnExplore.layer.cornerRadius = 25
    }
    
    func getQuote() {
        networker.getRandomQuote { [weak self] (data, status, error) -> (Void) in
            if let _ = error {
                return
            }
            if (status != nil) {
                guard let self = self else {return}
                guard let homeData = data else {return}
                self.homeData = homeData
                DispatchQueue.main.async {
                    self.lblQuote.text = self.homeData?.quote
                    self.lblAuthorName.text = self.homeData?.author
                }
            }
            
        }
    }
    
    @IBAction func btnExploreWithUsTapped(_ sender: Any) {
        let storyboard = UIStoryboard.init(name: "Chapters", bundle: nil)
        guard let controller = storyboard.instantiateViewController(withIdentifier: "Chapters") as? ChaptersViewController else {return}
        self.navigationItem.title = ""
        self.navigationController?.pushViewController(controller, animated: false)
        
    }
    
}

