import GoogleSignIn
import SwiftUI

struct HomeView: View {
    let user: AppUser
    @EnvironmentObject var auth: AuthViewModel
    @State private var selectedTab = 0

    var body: some View {
        TabView(selection: $selectedTab) {
            TopicsView(user: user)
                .tabItem {
                    Label("Topics", systemImage: "book.fill")
                }
                .tag(0)
            ProfileView(user: user)
                .tabItem {
                    Label("Profile", systemImage: "person.fill")
                }
                .tag(1)
        }
    }
}  //
//  HomeView.swift
//  AILearningSwift
//
//  Created by Vu Quoc An on 10.9.2025.
//
