//
//  TabBarViewController.swift
//  ShuffleMe
//
//  Created by Sagar Sahu on 11/11/22.
//

import UIKit

class TabBarViewController: UITabBarController {
    
    var poiContentData = [String: String]()

    override func viewDidLoad() {
        super.viewDidLoad()
        self.title = "Point Of Interest Content"
        self.clearBackButtonTitle()
    }
    
}
