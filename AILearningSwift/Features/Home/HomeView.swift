import SwiftUI
import GoogleSignIn

struct HomeView: View {
  let user: AppUser
  @EnvironmentObject var auth: AuthViewModel

  var body: some View {
    VStack(spacing: 12) {
      Text("Signed In ✅").font(.title).bold()

        Text(user.userName)
        Text(user.email)

      Button(role: .destructive) {
          Task {
              await auth.signOut()
          }
      } label: {
        Text("Sign Out")
          .frame(maxWidth: .infinity)
          .padding()
          .background(Color(.systemGray6))
          .clipShape(RoundedRectangle(cornerRadius: 12))
      }
    }
  }
}//
//  HomeView.swift
//  AILearningSwift
//
//  Created by Vu Quoc An on 10.9.2025.
//

wh
