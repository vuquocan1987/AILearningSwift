import Foundation
import SwiftData

// MARK: - SwiftData Models

@Model
final class TopicEntity {
    @Attribute(.unique) var id: UUID
    var name: String
    var slug: String
    var descriptionText: String?
    var parentId: UUID?
    var sortOrder: Int
    var createdAt: Date
    var updatedAt: Date
    var lastSyncedAt: Date?
    
    // Relationships
    @Relationship(deleteRule: .cascade, inverse: \QuestionEntity.topic)
    var questions: [QuestionEntity]?
    
    init(id: UUID, name: String, slug: String, descriptionText: String?,
         parentId: UUID?, sortOrder: Int, createdAt: Date, updatedAt: Date) {
        self.id = id
        self.name = name
        self.slug = slug
        self.descriptionText = descriptionText
        self.parentId = parentId
        self.sortOrder = sortOrder
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.lastSyncedAt = Date()
    }
    
    // Convert to domain model
    func toDomain() -> Topic {
        Topic(
            id: id,
            name: name,
            slug: slug,
            description: descriptionText,
            parentId: parentId,
            sortOrder: sortOrder,
            createdAt: createdAt,
            updatedAt: updatedAt
        )
    }
    
    // Create from domain model
    static func from(_ topic: Topic) -> TopicEntity {
        TopicEntity(
            id: topic.id,
            name: topic.name,
            slug: topic.slug,
            descriptionText: topic.description,
            parentId: topic.parentId,
            sortOrder: topic.sortOrder,
            createdAt: topic.createdAt,
            updatedAt: topic.updatedAt
        )
    }
}

@Model
final class QuestionEntity {
    @Attribute(.unique) var id: UUID
    var topicId: UUID
    var questionText: String
    var questionType: String
    var explanation: String?
    var points: Int
    var difficultyLevel: Int
    var createdAt: Date
    var updatedAt: Date
    var lastSyncedAt: Date?
    
    // Relationships
    var topic: TopicEntity?
    
    @Relationship(deleteRule: .cascade, inverse: \ChoiceEntity.question)
    var choices: [ChoiceEntity]?
    
    @Relationship(deleteRule: .cascade, inverse: \CorrectAnswerEntity.question)
    var correctAnswers: [CorrectAnswerEntity]?
    
    init(id: UUID, topicId: UUID, questionText: String, questionType: String,
         explanation: String?, points: Int, difficultyLevel: Int,
         createdAt: Date, updatedAt: Date) {
        self.id = id
        self.topicId = topicId
        self.questionText = questionText
        self.questionType = questionType
        self.explanation = explanation
        self.points = points
        self.difficultyLevel = difficultyLevel
        self.createdAt = createdAt
        self.updatedAt = updatedAt
        self.lastSyncedAt = Date()
    }
}

@Model
final class ChoiceEntity {
    @Attribute(.unique) var id: UUID
    var questionId: UUID
    var choiceText: String
    var isCorrect: Bool
    var sortOrder: Int
    
    var question: QuestionEntity?
    
    init(id: UUID, questionId: UUID, choiceText: String, isCorrect: Bool, sortOrder: Int) {
        self.id = id
        self.questionId = questionId
        self.choiceText = choiceText
        self.isCorrect = isCorrect
        self.sortOrder = sortOrder
    }
}

@Model
final class CorrectAnswerEntity {
    @Attribute(.unique) var id: UUID
    var questionId: UUID
    var answerText: String
    var isCaseSensitive: Bool
    var isExactMatch: Bool
    var points: Int
    var sortOrder: Int
    
    var question: QuestionEntity?
    
    init(id: UUID, questionId: UUID, answerText: String, isCaseSensitive: Bool,
         isExactMatch: Bool, points: Int, sortOrder: Int) {
        self.id = id
        self.questionId = questionId
        self.answerText = answerText
        self.isCaseSensitive = isCaseSensitive
        self.isExactMatch = isExactMatch
        self.points = points
        self.sortOrder = sortOrder
    }
}

@Model
final class UserSessionEntity {
    @Attribute(.unique) var id: UUID
    var userId: UUID
    var topicId: UUID?
    var sessionName: String?
    var totalQuestions: Int
    var completedQuestions: Int
    var totalScore: Int
    var maxPossibleScore: Int
    var startedAt: Date
    var completedAt: Date?
    
    @Relationship(deleteRule: .cascade, inverse: \UserAnswerEntity.session)
    var answers: [UserAnswerEntity]?
    
    init(id: UUID, userId: UUID, topicId: UUID?, sessionName: String?,
         totalQuestions: Int, completedQuestions: Int, totalScore: Int,
         maxPossibleScore: Int, startedAt: Date, completedAt: Date?) {
        self.id = id
        self.userId = userId
        self.topicId = topicId
        self.sessionName = sessionName
        self.totalQuestions = totalQuestions
        self.completedQuestions = completedQuestions
        self.totalScore = totalScore
        self.maxPossibleScore = maxPossibleScore
        self.startedAt = startedAt
        self.completedAt = completedAt
    }
}

@Model
final class UserAnswerEntity {
    @Attribute(.unique) var id: UUID
    var sessionId: UUID
    var questionId: UUID
    var choiceId: UUID?
    var answerText: String?
    var isCorrect: Bool?
    var pointsEarned: Int
    var timeSpentSeconds: Int?
    var answeredAt: Date
    
    var session: UserSessionEntity?
    
    init(id: UUID, sessionId: UUID, questionId: UUID, choiceId: UUID?,
         answerText: String?, isCorrect: Bool?, pointsEarned: Int,
         timeSpentSeconds: Int?, answeredAt: Date) {
        self.id = id
        self.sessionId = sessionId
        self.questionId = questionId
        self.choiceId = choiceId
        self.answerText = answerText
        self.isCorrect = isCorrect
        self.pointsEarned = pointsEarned
        self.timeSpentSeconds = timeSpentSeconds
        self.answeredAt = answeredAt
    }
}
//
//  Models.swift
//  AILearningSwift
//
//  Created by Vu Quoc An on 5.10.2025.
//

