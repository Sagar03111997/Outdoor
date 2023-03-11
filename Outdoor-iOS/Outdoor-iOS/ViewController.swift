//
//  ViewController.swift
//  Outdoor-iOS
//
//  Created by Sagar Sahu on 2/12/23.
//

import UIKit

class ViewController: UIViewController {
    
    @IBOutlet weak var btnExplore: UIButton!
    
    
    override func viewDidLoad() {
        super.viewDidLoad()
        initialSetup()
        
    }
    
    func initialSetup() {
        btnExplore.layer.cornerRadius = 25
    }
    
    
    @IBAction func btnExploreWithUsTapped(_ sender: Any) {
        

        let storyboard = UIStoryboard.init(name: "Chapters", bundle: nil)
        let controller = storyboard.instantiateViewController(withIdentifier: "Chapters")
        guard let navigationController = UIApplication.shared.windows.first?.rootViewController as? UINavigationController else { return }
        navigationController.pushViewController(controller, animated: false)
        
//        let storyboard = UIStoryboard.init(name: "Chapters", bundle: nil)
//        guard let allSet = storyboard.instantiateViewController(withIdentifier: "Chapters") as? ChaptersViewController else { return }
//        allSet.modalPresentationStyle = UIModalPresentationStyle.overCurrentContext
//        allSet.modalTransitionStyle = UIModalTransitionStyle.crossDissolve
//        self.present(allSet, animated: false, completion: nil)
        
    }
    
}
