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
    
    // MARK:- IBOutlets
    @IBOutlet weak var btnExplore: UIButton!
    @IBOutlet weak var lblQuote: UILabel!
    @IBOutlet weak var lblAuthorName: UILabel!
    @IBOutlet weak var mainView: UIView!
    
    // MARK:- Variable Declaration
    let networker = HomeModel.shared
    var homeData = [HomeData]()
    var quotesOffline = [Quotes]()
    var downloadContent: DownloadContent?
    
    let context = (UIApplication.shared.delegate as! AppDelegate).persistentContainer.viewContext
    
    
    // MARK:- LifeCycle Methods
    override func viewWillAppear(_ animated: Bool) {
        navigationController?.setNavigationBarHidden(true, animated: true)
        btnExplore.isHidden = true
        setupInitialUI()
        getQuotes()
    }
    
    private func setupInitialUI() {
        mainView.isHidden = true
        ProgressHUD.show("Please do not refresh or go back till we download the content for you.", interaction: false)
        view.backgroundColor = UIColor(named: "outdoor-color-background")
        btnExplore.layer.cornerRadius = 25
    }
    
    
    @IBAction func btnExploreWithUsTapped(_ sender: Any) {
        let storyboard = UIStoryboard.init(name: "Chapters", bundle: nil)
        guard let controller = storyboard.instantiateViewController(withIdentifier: "Chapters") as? ChaptersViewController else {return}
        self.navigationItem.title = ""
        self.navigationController?.pushViewController(controller, animated: false)
        
    }
    
    func getQuotes() {
        // Fetch quotes from Core Data
        let fetchRequest: NSFetchRequest<Quotes> = Quotes.fetchRequest()
        self.quotesOffline = CoreDataManager.shared.loadItems(with: fetchRequest)

        // Check if quotes are available in Core Data
        if !self.quotesOffline.isEmpty {
            // Pick a random quote from Core Data
            if let randomQuote = self.quotesOffline.randomElement() {
                DispatchQueue.main.async {
                    self.btnExplore.isHidden = false
                    self.lblQuote.text = randomQuote.quote
                    self.lblAuthorName.text = self.formatAuthorName(author: randomQuote.author)
                    ProgressHUD.dismiss()
                    self.mainView.isHidden = false
                }
            }
        } else {
            // Fetch quotes from API
            fetchQuotesFromAPI()
        }
        
    }

    func fetchQuotesFromAPI() {
        networker.getRandomQuote { [weak self] (data, status, error) in
            guard let self = self else { return }

            if let error = error {
                UtilityMethods.sharedInstance.showSimpleAlertViewWith(alertTitle: "Something went wrong!", alertMessage: error.localizedDescription)
                return
            }

            if status == true, let quotes = data {
                self.saveData(quotes: quotes)
                DispatchQueue.main.async {
                    if let quote = quotes.first {
                        self.displayQuote(quote)
                        self.downloadData()  // Start downloading other data
                    }
                    self.mainView.isHidden = false
                }
            }
        }
    }
    
    func displayQuote(_ quote: HomeData) {
        self.lblQuote.text = quote.quote
        self.lblAuthorName.text = self.formatAuthorName(author: quote.author)
    }


    
    func downloadData() {
        downloadContent = DownloadContent(networker: ChaptersModel.shared, poiNetworker: PointOfInterestModel.shared, poiContentNetworker: PointOfInterestContentModel.shared, coreDataManager: CoreDataManager.shared)
        downloadContent?.startFetchingData { error in
            if let error = error {
                UtilityMethods.sharedInstance.showSimpleAlertViewWith(alertTitle: "Something went wrong!", alertMessage: error.localizedDescription)
                return
            }
            ProgressHUD.dismiss()
            self.btnExplore.isHidden = false
        }
    }

    func formatAuthorName(author: String?) -> String {
        guard let author = author, !author.lowercased().contains("unknown") else {
            return "- John Muir"
        }
        return "- \(author)"
    }
    
    func saveData(quotes: [HomeData]) {
        
        CoreDataManager.shared.deleteAllData(forEntity: "Quotes")
        
        for quote in quotes {
            let item = Quotes(context: self.context)
            item.author = quote.author
            item.quote = quote.quote
            self.quotesOffline.append(item)
            CoreDataManager.shared.saveItems()
        }
    }
    
}

