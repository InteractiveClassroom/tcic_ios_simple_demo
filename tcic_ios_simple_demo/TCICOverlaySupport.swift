//
//  TCICOverlaySupport.swift
//  tcic_ios_simple_demo
//

import UIKit

struct HeaderMorePanelContext {
    let roomId: String
    let userId: String

    var shareText: String {
        """
        TCIC 课堂分享
        课堂 ID: \(roomId)
        用户 ID: \(userId)
        """
    }
}

extension UIViewController {
    func topMostPresentedViewController() -> UIViewController {
        var current = self
        while let presented = current.presentedViewController {
            current = presented
        }
        return current
    }

    func presentAlert(title: String, message: String) {
        let alertController = UIAlertController(
            title: title,
            message: message,
            preferredStyle: .alert
        )
        alertController.addAction(UIAlertAction(title: "确定", style: .default))
        present(alertController, animated: true)
    }
}
