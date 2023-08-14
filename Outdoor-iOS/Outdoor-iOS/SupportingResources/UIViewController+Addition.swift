//
//  UIViewController+Addition.swift
//  Outdoor-iOS
//
//  Created by Sagar Sahu on 4/16/23.
//

import Foundation
import UIKit

extension UIViewController {
    
    func navigationBackButton() {
        self.navigationItem.leftBarButtonItem = UIBarButtonItem(image: UIImage(named: "backButton"), style: .plain, target: self, action: #selector(popUpViewController))
        self.navigationItem.leftBarButtonItem?.tintColor = UIColor(named: "outdoor-color-navigation-back-button")
    }
    
    @objc func popUpViewController () {
        self.navigationController?.popViewController(animated: true)
    }
    
}

