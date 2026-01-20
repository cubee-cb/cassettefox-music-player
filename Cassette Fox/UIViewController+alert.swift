//
//  Common.swift
//  Cassette Fox
//
//  Created by Curin on 18/10/2025.
//

import Foundation
import UIKit

extension UIViewController {

    // based on standard displayMessage() function
    static func alert(title: String, message: String) {
        let alertController = UIAlertController(title: title, message: message, preferredStyle: .alert)
        alertController.addAction(UIAlertAction(title: "Close", style: .default, handler: nil))
        
        // idk why this doesn't work
        //self.present(alertController, animated: true, completion: nil)
    }

}
