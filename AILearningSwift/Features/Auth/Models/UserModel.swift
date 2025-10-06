//
//  UserModel.swift
//  AILearningSwift
//
//  Created by Vu Quoc An on 16.9.2025.
//

import Foundation

struct AppUser: Codable, Identifiable, Equatable {
    let id: UUID?
    var userName: String
    var email: String
    var createdAt: Date?
    var updatedAt: Date?
    
    enum CodingKeys: String, CodingKey {
        case id
        case userName = "username"
        case email
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
}
