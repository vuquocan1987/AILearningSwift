import Foundation
import GoogleSignIn
import UIKit

final class AuthViewModel: ObservableObject {
  @Published var user: GIDGoogleUser? = nil
  @Published var isRestoring = false
  @Published var errorMessage: String? = nil

  // Your Web client ID from Google Cloud Console
  private let webClientID = "YOUR_WEB_CLIENT_ID.apps.googleusercontent.com"

  func restore() {
    guard !isRestoring else { return }
    isRestoring = true
    GIDSignIn.sharedInstance.restorePreviousSignIn { [weak self] user, error in
      DispatchQueue.main.async {
        self?.isRestoring = false
        if let error = error {
          self?.errorMessage = error.localizedDescription
          self?.user = nil
          return
        }
        self?.user = user
      }
    }
  }

  func signIn() {
    let config = GIDConfiguration(clientID: webClientID)
    GIDSignIn.sharedInstance.configuration = config

    guard let rootVC = Self.topViewController() else {
      self.errorMessage = "Unable to find a presenting view controller."
      return
    }

    GIDSignIn.sharedInstance.signIn(withPresenting: rootVC) { [weak self] result, error in
      DispatchQueue.main.async {
        if let error = error {
          self?.errorMessage = error.localizedDescription
          return
        }
        self?.user = result?.user
        // If you need the ID token for your backend / Supabase:
        // let idToken = result?.user.idToken?.tokenString
      }
    }
  }

  func signOut() {
    GIDSignIn.sharedInstance.signOut()
    user = nil
  }

  // MARK: - Helpers
  private static func topViewController(
    base: UIViewController? = UIApplication.shared.connectedScenes
      .compactMap { $0 as? UIWindowScene }
      .flatMap { $0.windows }
      .first { $0.isKeyWindow }?.rootViewController
  ) -> UIViewController? {
    if let nav = base as? UINavigationController {
      return topViewController(base: nav.visibleViewController)
    }
    if let tab = base as? UITabBarController, let selected = tab.selectedViewController {
      return topViewController(base: selected)
    }
    if let presented = base?.presentedViewController {
      return topViewController(base: presented)
    }
    return base
  }
}//
//  AuthViewModel.swift
//  AILearningSwift
//
//  Created by Vu Quoc An on 9.9.2025.
//

