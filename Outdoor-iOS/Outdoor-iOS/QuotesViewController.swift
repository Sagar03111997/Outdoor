//
//  ViewController.swift
//  Outdoor-iOS
//
//  Created by Sagar Sahu on 2/12/23.
//

import UIKit
import ProgressHUD
import CoreData

class QuotesViewController: UIViewController {
    
    @IBOutlet weak var btnExplore: UIButton!
    @IBOutlet weak var lblQuote: UILabel!
    @IBOutlet weak var lblAuthorName: UILabel!
    @IBOutlet weak var mainView: UIView!
    
    let networker = HomeModel.shared
    var homeData: HomeData?
    
    override func viewWillAppear(_ animated: Bool) {
        navigationController?.setNavigationBarHidden(true, animated: true)
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        mainView.isHidden = true
        ProgressHUD.show()
        getQuote()
    }
    
    func initialSetup() {
        view.backgroundColor = UIColor(named: "outdoor-color-background")
        mainView.isHidden = false
        btnExplore.layer.cornerRadius = 25
    }
    
    func getQuote() {
        let appDelegate = UIApplication.shared.delegate as! AppDelegate
        let context = appDelegate.persistentContainer.viewContext
        let fetchRequest = NSFetchRequest<NSFetchRequestResult>(entityName: "Quotes")
        
        do {
            let result = try context.fetch(fetchRequest)
            if let quote = result.first as? Quotes {
                // Display data from Core Data
                ProgressHUD.dismiss()
                self.initialSetup()
                self.lblQuote.text = quote.quote
                if let author = quote.author {
                    if author == "Unknown" || author == "unknown" {
                        self.lblAuthorName.text = "- John Muir"
                    } else {
                        self.lblAuthorName.text = "- \(author)"
                    }
                }
            } else {
                // Fetch from API since no data in Core Data
                networker.getRandomQuote { [weak self] (data, status, error) -> Void in
                    if error != nil {
                        UtilityMethods.sharedInstance.showSimpleAlertViewWith(alertTitle: "No Internet Connectivity", alertMessage: "Please check your internet connection and try again.")
                        return
                    }
                    if (status != nil) {
                        ProgressHUD.dismiss()
                        guard let self = self else { return }
                        guard let homeData = data else { return }
                        self.initialSetup()
                        self.homeData = homeData
                        DispatchQueue.main.async {
                            self.lblQuote.text = self.homeData?.quote
                            if let author = self.homeData?.author {
                                if author == "Unknown" || author == "unknown" {
                                    self.lblAuthorName.text = "- John Muir"
                                } else {
                                    self.lblAuthorName.text = "- \(author)"
                                }
                            }
                        }
                        
                        // Save to Core Data
                        self.networker.saveQuoteToCoreData(homeData.quote, homeData.author)
                    }
                }
            }
        } catch {
            print("Error fetching data from Core Data: \(error)")
        }
    }
    
    @IBAction func btnExploreWithUsTapped(_ sender: Any) {
        let storyboard = UIStoryboard.init(name: "Chapters", bundle: nil)
        guard let controller = storyboard.instantiateViewController(withIdentifier: "Chapters") as? ChaptersViewController else {return}
        self.navigationItem.title = ""
        self.navigationController?.pushViewController(controller, animated: false)
        
    }
    
}

