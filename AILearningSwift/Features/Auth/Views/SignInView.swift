//
//  SignInView.swift
//  AILearningSwift
//
//  Created by Vu Quoc An on 10.9.2025.
//

import SwiftUI

struct SignInView: View {
  @EnvironmentObject var auth: AuthViewModel

  var body: some View {
    VStack(spacing: 16) {
      Text("Welcome").font(.largeTitle).bold()
      Text("Please sign in with Google to continue.")
        .foregroundStyle(.secondary)

      Button {
          Task {
              await  auth.signIn()
          }

      } label: {
        HStack {
          Image(systemName: "g.circle")
          Text("Sign in with Google").fontWeight(.semibold)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.systemGray6))
        .clipShape(RoundedRectangle(cornerRadius: 12))
      }
    }
    .padding()
  }
}
