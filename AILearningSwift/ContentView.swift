import SwiftUI
import GoogleSignIn

struct ContentView: View {
  @EnvironmentObject var auth: AuthViewModel

  var body: some View {
    Group {
      if auth.isRestoring {
        ProgressView("Restoring session…")
      } else if let user = auth.user {
        HomeView(user: user)
      } else {
        SignInView()
      }
    }
    .padding()
    // If you prefer, you can keep this in MyApp instead.
    .onOpenURL { url in
      _ = GIDSignIn.sharedInstance.handle(url)
    }
    .onAppear {
        Task { await auth.restore(email:nil, userName:nil)}
    }
  }
}

#Preview {
  ContentView().environmentObject(AuthViewModel())
}
