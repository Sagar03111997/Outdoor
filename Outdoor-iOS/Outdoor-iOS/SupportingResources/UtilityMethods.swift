//
//  UtilityMethods.swift
//  Outdoor-iOS
//
//  Created by Sagar Sahu on 4/15/23.
//

import Foundation
import UIKit

///The class is for helper methods.
class UtilityMethods: NSObject {
    static let sharedInstance = UtilityMethods()
    private override init() {}
    
    func underLineText() {
        let underLine: [NSAttributedString.Key: Any] = [
            .font: UIFont.systemFont(ofSize: 14),
            .foregroundColor: ColorConstant.MainThemeColorConstants.primaryThemeColor.cgColor,
            .underlineStyle: NSUnderlineStyle.single.rawValue
        ]
    }
    
    // MARK: UIALertView methods
    func showSimpleAlertViewWith(alertTitle: String, alertMessage: String) {
        let dialogMessage = UIAlertController(title: alertTitle, message: alertMessage, preferredStyle: .alert)
        let ok = UIAlertAction(title: "OK", style: .default, handler: { (action) -> Void in
         })
        dialogMessage.addAction(ok)
        UtilityMethods.runAfterDelay(0.3, block: {
            var topViewController = UIApplication.shared.windows.first?.rootViewController
            while (topViewController!.presentedViewController) != nil {
                topViewController = topViewController!.presentedViewController
            }
            topViewController?.present(dialogMessage, animated: true, completion: nil)
        })
    }
    
    func setupSearchBar(searchBar: UISearchBar) {
        searchBar.barTintColor = UIColor(named: "outdoor-color-background")
        searchBar.tintColor = UIColor(named: "outdoor-color-title-label")
        searchBar.searchBarStyle = .minimal
        
        if let searchTextField = searchBar.value(forKey: "searchField") as? UITextField {
            searchTextField.backgroundColor = UIColor(named: "outdoor-color-search-background")
            searchTextField.textColor = UIColor(named: "outdoor-color-title-label")
            searchTextField.layer.cornerRadius = 10
            searchTextField.layer.masksToBounds = true
            
            if let placeholder = searchTextField.placeholder {
                searchTextField.attributedPlaceholder = NSAttributedString(string: placeholder, attributes: [NSAttributedString.Key.foregroundColor: UIColor(named: "outdoor-color-title-label")!])
            }
            
            if let glassIconView = searchTextField.leftView as? UIImageView {
                glassIconView.image = glassIconView.image?.withRenderingMode(UIImage.RenderingMode.alwaysTemplate)
                glassIconView.tintColor = UIColor(named: "outdoor-color-title-label")
            }
        }
    }
    
    class func runAfterDelay(_ delay: TimeInterval, block: @escaping () -> Void) {
        let time = DispatchTime.now() + Double(Int64(delay * Double(NSEC_PER_SEC))) / Double(NSEC_PER_SEC)
        DispatchQueue.main.asyncAfter(deadline: time, execute: block)
    }
    
  
    func showSimpleAlertViewWithForInternetConnectivity(alertTitle: String, alertMessage: String) {
        let dialogMessage = UIAlertController(title: alertTitle, message: alertMessage, preferredStyle: .alert)
        
        let okAction = UIAlertAction(title: "OK", style: .default) { _ in
            if !GlobalConstant.isConnectedToInternet() {
                self.showSimpleAlertViewWithForInternetConnectivity(alertTitle: alertTitle, alertMessage: alertMessage)
            }
        }
        
        dialogMessage.addAction(okAction)
        
        DispatchQueue.main.async {
            var topViewController = UIApplication.shared.windows.first?.rootViewController
            while let presentedViewController = topViewController?.presentedViewController {
                topViewController = presentedViewController
            }
            
            topViewController?.present(dialogMessage, animated: true, completion: nil)
        }
    }
}
