//
//  AppDelegate.swift
//  AILearningSwift
//
//  Created by Vu Quoc An on 8.9.2025.
//

import UIKit
import GoogleSignIn

class AppDelegate: NSObject, UIApplicationDelegate {
    // Called when your app is asked to open a URL (like Google Sign-In redirect)
    func application(
        _ app: UIApplication,
        open url: URL,
        options: [UIApplication.OpenURLOptionsKey : Any] = [:]
    ) -> Bool {
        // Let Google Sign-In SDK try to handle the URL
        if GIDSignIn.sharedInstance.handle(url) {
            return true
        }

        // Handle other custom URL schemes here if needed
        return false
    }
}
