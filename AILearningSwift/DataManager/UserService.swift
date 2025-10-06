//
//  UserService.swift
//  AILearningSwift
//
//  Created by Vu Quoc An on 16.9.2025.
//

import Supabase
import Foundation

final class UserService {
    static var shared = UserService(supabase: SupabaseManager.shared)
    private var supabase: SupabaseClient
    private init(supabase: SupabaseClient){
        self.supabase = supabase
    }

    func fetchUsers(uuid:String) async throws -> AppUser {
        let user: AppUser = try await supabase
            .from("users")
            .select("*")
            .eq("id", value: uuid)
            .single()
            .execute()
            .value
        return user
    }
    
    func upsertUser(uuid:UUID, email: String?, userName: String?) async throws -> AppUser {
        var appUser : AppUser
        if let email = email, let userName = userName {
            appUser = try await supabase
                        .from("users")
                        .upsert(["id":uuid.uuidString, "email":email, "username":userName], onConflict: "id")
                        .single()
                        .execute()
                        .value
        }
        else {
            appUser = try await supabase
                    .from("users")
                    .select("*")
                    .eq("id", value: uuid)
                    .single()
                    .execute()
                    .value
        }
        return appUser
    }
    
    func createUser(userName:String, email:String) async throws -> AppUser {
        let newUser = AppUser(
            id: nil,
            userName: userName,
            email: email,
            createdAt: nil,
            updatedAt: nil
        )
        let dbNewUser: AppUser = try await supabase
            .from("users")
            .insert(newUser)
            .select()
            .single()
            .execute()
            .value
        return dbNewUser
    }
}
