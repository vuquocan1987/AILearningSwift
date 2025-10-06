//
//  TopicModel.swift
//  AILearningSwift
//
//  Created by Vu Quoc An on 2.10.2025.
//
import Foundation

struct Topic: Identifiable, Codable {
    let id: UUID
    let name: String
    let slug: String
    let description: String?
    let parentId: UUID?
    let sortOrder: Int
    let createdAt: Date
    let updatedAt: Date
    
    enum CodingKeys: String, CodingKey {
        case id, name, slug, description
        case parentId = "parent_id"
        case sortOrder = "sort_order"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
}
