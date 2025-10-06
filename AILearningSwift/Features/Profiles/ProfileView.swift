//
//  ProfileView.swift
//  AILearningSwift
//
//  Created by Vu Quoc An on 2.10.2025.
//
import SwiftUI

struct ProfileView: View {
    let user: AppUser
    @EnvironmentObject var auth: AuthViewModel
    
    var body: some View {
        NavigationView {
            VStack(spacing: 24){
                VStack(spacing: 12){
                    Image(systemName: "person.circle.fill")
                        .resizable()
                        .frame(width: 80, height: 80)
                        .foregroundStyle(.blue)
                    
                    Text(user.userName)
                        .font(.title2)
                        .bold()
                    
                    Text(user.email)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                }
                .padding(.top, 40)
                
                Spacer()
                
                Button(role: .destructive){
                    Task {
                        await auth.signOut()
                    }
                } label: {
                    HStack {
                        Image(systemName:"rectangle.portrait.and.arrow.right")
                        Text("Sign Out")
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color(.systemRed).opacity(0.1))
                    .foregroundStyle(.red)
                    .clipShape(RoundedRectangle(cornerRadius: 12))
                }
                .padding(.horizontal)
                .padding(.bottom, 40)
            }
            .navigationTitle(Text("Profile"))
        }
    }
}
