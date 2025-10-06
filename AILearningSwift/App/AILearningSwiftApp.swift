//
//  AILearningSwiftApp.swift
//  AILearningSwift
//
//  Created by Vu Quoc An on 8.9.2025.
//

import SwiftUI
import GoogleSignIn
@main
struct AILearningSwiftApp: App {
    var body: some Scene {
        WindowGroup {
            ContentView().onOpenURL(perform: { url in
                GIDSignIn.sharedInstance.handle(url)}
            )
        }
    }
}
