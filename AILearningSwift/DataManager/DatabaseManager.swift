//
//  DatabaseManager.swift
//  AILearningSwift
//
//  Created by Vu Quoc An on 5.10.2025.
//

import Foundation
import SwiftData
import Supabase


@MainActor
class DatabaseManager {
    static let shared = DatabaseManager()
    
    let container: ModelContainer
    let context: ModelContext
    
    private init() {
        do {
            let schema = Schema([
                TopicEntity.self,
                QuestionEntity.self,
                ChoiceEntity.self,
                CorrectAnswerEntity.self,
                UserSessionEntity.self,
                UserAnswerEntity.self
            ])
            
            let config = ModelConfiguration(
                schema: schema,
                isStoredInMemoryOnly: false,
                allowsSave: true
            )
            
            container = try ModelContainer(for: schema, configurations: [config])
            context = ModelContext(container)
            
            print("✅ Database initialized successfully")
        } catch {
            fatalError("Failed to initialize database: \(error)")
        }
    }
    
    // MARK: - Topics Operations
    
    func saveTopics(_ topics: [Topic]) throws {
        // Delete existing topics
        try context.delete(model: TopicEntity.self)
        
        // Insert new topics
        for topic in topics {
            let entity = TopicEntity.from(topic)
            context.insert(entity)
        }
        
        try context.save()
        print("💾 Saved \(topics.count) topics to database")
    }
    
    func fetchAllTopics() throws -> [Topic] {
        let descriptor = FetchDescriptor<TopicEntity>(
            sortBy: [SortDescriptor(\.sortOrder)]
        )
        let entities = try context.fetch(descriptor)
        return entities.map { $0.toDomain() }
    }
    
    func fetchTopic(id: UUID) throws -> Topic? {
        let predicate = #Predicate<TopicEntity> { $0.id == id }
        let descriptor = FetchDescriptor<TopicEntity>(predicate: predicate)
        return try context.fetch(descriptor).first?.toDomain()
    }
    
    func fetchRootTopics() throws -> [Topic] {
        let predicate = #Predicate<TopicEntity> { $0.parentId == nil }
        let descriptor = FetchDescriptor<TopicEntity>(
            predicate: predicate,
            sortBy: [SortDescriptor(\.sortOrder)]
        )
        let entities = try context.fetch(descriptor)
        return entities.map { $0.toDomain() }
    }
    
    func fetchChildTopics(parentId: UUID) throws -> [Topic] {
        let predicate = #Predicate<TopicEntity> { $0.parentId == parentId }
        let descriptor = FetchDescriptor<TopicEntity>(
            predicate: predicate,
            sortBy: [SortDescriptor(\.sortOrder)]
        )
        let entities = try context.fetch(descriptor)
        return entities.map { $0.toDomain() }
    }
    
    // MARK: - Questions Operations
    
    func saveQuestions(_ questions: [QuestionEntity]) throws {
        for question in questions {
            context.insert(question)
        }
        try context.save()
        print("💾 Saved \(questions.count) questions to database")
    }
    
    func fetchQuestions(forTopicId topicId: UUID) throws -> [QuestionEntity] {
        let predicate = #Predicate<QuestionEntity> { $0.topicId == topicId }
        let descriptor = FetchDescriptor<QuestionEntity>(predicate: predicate)
        return try context.fetch(descriptor)
    }
    
    func fetchQuestion(id: UUID) throws -> QuestionEntity? {
        let predicate = #Predicate<QuestionEntity> { $0.id == id }
        let descriptor = FetchDescriptor<QuestionEntity>(predicate: predicate)
        return try context.fetch(descriptor).first
    }
    
    // MARK: - User Progress Operations
    
    func saveUserSession(_ session: UserSessionEntity) throws {
        context.insert(session)
        try context.save()
    }
    
    func fetchUserSessions(userId: UUID) throws -> [UserSessionEntity] {
        let predicate = #Predicate<UserSessionEntity> { $0.userId == userId }
        let descriptor = FetchDescriptor<UserSessionEntity>(
            predicate: predicate,
            sortBy: [SortDescriptor(\.startedAt, order: .reverse)]
        )
        return try context.fetch(descriptor)
    }
    
    func saveUserAnswer(_ answer: UserAnswerEntity) throws {
        context.insert(answer)
        try context.save()
    }
    
    // MARK: - Sync Status
    
    func needsSync() throws -> Bool {
        let descriptor = FetchDescriptor<TopicEntity>()
        let count = try context.fetchCount(descriptor)
        return count == 0
    }
    
    func getLastSyncDate() throws -> Date? {
        var descriptor = FetchDescriptor<TopicEntity>(
            sortBy: [SortDescriptor(\.lastSyncedAt, order: .reverse)]
        )
        descriptor.fetchLimit = 1
        return try context.fetch(descriptor).first?.lastSyncedAt
    }
    
    // MARK: - Clear Data
    
    func clearAllData() throws {
        try context.delete(model: TopicEntity.self)
        try context.delete(model: QuestionEntity.self)
        try context.delete(model: ChoiceEntity.self)
        try context.delete(model: CorrectAnswerEntity.self)
        try context.save()
        print("🗑️ Cleared all database data")
    }
    
    func clearUserData() throws {
        try context.delete(model: UserSessionEntity.self)
        try context.delete(model: UserAnswerEntity.self)
        try context.save()
        print("🗑️ Cleared all user data")
    }
}

// MARK: - Data Sync Manager

@MainActor
class DataSyncManager {
    static let shared = DataSyncManager(supabase: SupabaseManager.shared)
    
    private let database = DatabaseManager.shared
    private let supabase: SupabaseClient
    
    // Sync interval (15 minutes)
    private let syncInterval: TimeInterval = 15 * 60
    
    init(supabase: SupabaseClient) {
        // Initialize Supabase - replace with your credentials
        self.supabase = supabase
    }
    
    // MARK: - Topics Sync
    
    func syncTopics(forceRefresh: Bool = false) async throws -> [Topic] {
        // Check if we need to sync
        if !forceRefresh {
            let lastSync = try? database.getLastSyncDate()
            if let lastSync = lastSync,
               Date().timeIntervalSince(lastSync) < syncInterval {
                // Use cached data
                print("📦 Using cached topics (synced \(Int(Date().timeIntervalSince(lastSync)))s ago)")
                return try database.fetchAllTopics()
            }
        }
        
        // Fetch from server
        print("🌐 Syncing topics from server...")
        let topics: [Topic] = try await supabase
            .from("topics")
            .select()
            .order("sort_order", ascending: true)
            .execute()
            .value
        
        // Save to local database
        try database.saveTopics(topics)
        
        return topics
    }
    
    func getTopics(forceRefresh: Bool = false) async throws -> [Topic] {
        // Try local database first
        if !forceRefresh {
            let localTopics = try database.fetchAllTopics()
            if !localTopics.isEmpty {
                // Check if we should sync in background
                Task {
                    try? await syncTopics(forceRefresh: false)
                }
                return localTopics
            }
        }
        
        // No local data, must sync
        return try await syncTopics(forceRefresh: true)
    }
    
    // MARK: - Questions Sync
    
    func syncQuestions(forTopicId topicId: UUID, forceRefresh: Bool = false) async throws -> [QuestionEntity] {
        // Check local database first
        if !forceRefresh {
            let localQuestions = try database.fetchQuestions(forTopicId: topicId)
            if !localQuestions.isEmpty {
                print("📦 Using cached questions")
                return localQuestions
            }
        }
        
        // Fetch from server
        print("🌐 Syncing questions from server...")
        
        // Fetch questions
        let questions: [QuestionData] = try await supabase
            .from("questions")
            .select()
            .eq("topic_id", value: topicId.uuidString)
            .execute()
            .value
        
        // Convert and save
        var questionEntities: [QuestionEntity] = []
        
        for q in questions {
            let entity = QuestionEntity(
                id: q.id,
                topicId: q.topicId,
                questionText: q.questionText,
                questionType: q.questionType,
                explanation: q.explanation,
                points: q.points,
                difficultyLevel: q.difficultyLevel,
                createdAt: q.createdAt,
                updatedAt: q.updatedAt
            )
            
            // Fetch and attach choices
            let choices: [ChoiceData] = try await supabase
                .from("choices")
                .select()
                .eq("question_id", value: q.id.uuidString)
                .execute()
                .value
            
            for choice in choices {
                let choiceEntity = ChoiceEntity(
                    id: choice.id,
                    questionId: q.id,
                    choiceText: choice.choiceText,
                    isCorrect: choice.isCorrect,
                    sortOrder: choice.sortOrder
                )
                entity.choices?.append(choiceEntity)
            }
            
            questionEntities.append(entity)
        }
        
        try database.saveQuestions(questionEntities)
        
        return questionEntities
    }
    
    // MARK: - Prefetch Data
    
    func prefetchAllData() async throws {
        print("🚀 Starting data prefetch...")
        
        // Sync topics
        let topics = try await syncTopics(forceRefresh: true)
        
        // Sync questions for all leaf topics
        var successCount = 0
        var failureCount = 0
        
        for topic in topics where topic.parentId != nil {
            let children = topics.filter { $0.parentId == topic.id }
            if children.isEmpty {
                // This is a leaf topic, fetch questions
                do {
                    let questions = try await syncQuestions(forTopicId: topic.id, forceRefresh: true)
                    successCount += 1
                    print("  ✓ Fetched \(questions.count) questions for '\(topic.name)'")
                } catch {
                    failureCount += 1
                    print("  ✗ Failed to fetch questions for '\(topic.name)': \(error.localizedDescription)")
                }
            }
        }
        
        print("✅ Prefetch complete! Success: \(successCount), Failed: \(failureCount)")
    }

}

// MARK: - Helper Models for Supabase

struct QuestionData: Codable {
    let id: UUID
    let topicId: UUID
    let questionText: String
    let questionType: String
    let explanation: String?
    let points: Int
    let difficultyLevel: Int
    let createdAt: Date
    let updatedAt: Date
    
    enum CodingKeys: String, CodingKey {
        case id
        case topicId = "topic_id"
        case questionText = "question_text"
        case questionType = "question_type"
        case explanation, points
        case difficultyLevel = "difficulty_level"
        case createdAt = "created_at"
        case updatedAt = "updated_at"
    }
}

struct ChoiceData: Codable {
    let id: UUID
    let questionId: UUID
    let choiceText: String
    let isCorrect: Bool
    let sortOrder: Int
    
    enum CodingKeys: String, CodingKey {
        case id
        case questionId = "question_id"
        case choiceText = "choice_text"
        case isCorrect = "is_correct"
        case sortOrder = "sort_order"
    }
}

