//
//  QuestionSelectionStrategies.swift
//  AILearningSwift
//
//  Created by Vu Quoc An on 7.10.2025.
//

import Foundation

// MARK: - Question Selection Strategy Protocol

protocol QuestionSelectionStrategy {
    /// Selects questions for the user to study based on the strategy
    func selectQuestions(
        from questions: [QuestionEntity],
        userProgress: UserProgress?,
        count: Int
    ) async throws -> [QuestionEntity]
    
    /// Name of the strategy for UI display
    var name: String { get }
    
    /// Description of how this strategy works
    var description: String { get }
}

// MARK: - Random Selection Strategy

/// Simple random selection (current implementation)
struct RandomSelectionStrategy: QuestionSelectionStrategy {
    var name: String { "Random" }
    var description: String { "Questions are selected randomly" }
    
    func selectQuestions(
        from questions: [QuestionEntity],
        userProgress: UserProgress?,
        count: Int
    ) async throws -> [QuestionEntity] {
        let shuffled = questions.shuffled()
        return Array(shuffled.prefix(count))
    }
}

// MARK: - Mastery-Based Strategy

/// Mastery-based selection (placeholder for future implementation)
struct MasteryBasedStrategy: QuestionSelectionStrategy {
    var name: String { "Mastery-Based" }
    var description: String { "Questions selected based on your mastery level" }
    
    func selectQuestions(
        from questions: [QuestionEntity],
        userProgress: UserProgress?,
        count: Int
    ) async throws -> [QuestionEntity] {
        // TODO: Implement mastery-based selection
        // Algorithm ideas:
        // 1. Prioritize questions with low mastery scores
        // 2. Use spaced repetition (questions due for review)
        // 3. Mix in some challenging questions
        // 4. Include periodic reviews of mastered content
        
        // For now, fall back to random
        return try await RandomSelectionStrategy().selectQuestions(
            from: questions,
            userProgress: userProgress,
            count: count
        )
    }
}

// MARK: - Progressive Difficulty Strategy

/// Difficulty progression strategy (placeholder)
struct ProgressiveStrategy: QuestionSelectionStrategy {
    var name: String { "Progressive" }
    var description: String { "Start easy, gradually increase difficulty" }
    
    func selectQuestions(
        from questions: [QuestionEntity],
        userProgress: UserProgress?,
        count: Int
    ) async throws -> [QuestionEntity] {
        // TODO: Implement progressive difficulty selection
        // Algorithm ideas:
        // 1. Start with lower difficulty levels
        // 2. Gradually increase based on performance
        // 3. Adapt to user's current skill level
        
        let sorted = questions.sorted { $0.difficultyLevel < $1.difficultyLevel }
        return Array(sorted.prefix(count))
    }
}

// MARK: - Weak Areas Focus Strategy

/// Focus on weak areas (future implementation)
struct WeakAreasFocusStrategy: QuestionSelectionStrategy {
    var name: String { "Weak Areas" }
    var description: String { "Focus on topics where you need more practice" }
    
    func selectQuestions(
        from questions: [QuestionEntity],
        userProgress: UserProgress?,
        count: Int
    ) async throws -> [QuestionEntity] {
        // TODO: Implement weak areas focus
        // Algorithm ideas:
        // 1. Identify topics with lowest accuracy
        // 2. Select more questions from those topics
        // 3. Mix with some review questions
        
        return try await RandomSelectionStrategy().selectQuestions(
            from: questions,
            userProgress: userProgress,
            count: count
        )
    }
}
