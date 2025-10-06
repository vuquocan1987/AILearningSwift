import SwiftUI

@main
struct AILearningSwiftApp: App {
  @StateObject private var auth = AuthViewModel()

  var body: some Scene {
    WindowGroup {
      ContentView()
        .environmentObject(auth)
    }
  }
}
