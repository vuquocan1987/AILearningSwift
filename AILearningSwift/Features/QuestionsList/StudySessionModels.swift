//
//  StudySessionModels.swift
//  AILearningSwift
//
//  Created by Vu Quoc An on 7.10.2025.
//

import Foundation

// MARK: - User Progress Model

struct UserProgress {
    let userId: UUID
    let topicId: UUID
    var masteryLevel: Double // 0.0 to 1.0
    var questionsAttempted: Int
    var correctAnswers: Int
    var lastStudiedAt: Date?
    
    var accuracyRate: Double {
        guard questionsAttempted > 0 else { return 0 }
        return Double(correctAnswers) / Double(questionsAttempted)
    }
    
    init(
        userId: UUID,
        topicId: UUID,
        masteryLevel: Double = 0.0,
        questionsAttempted: Int = 0,
        correctAnswers: Int = 0,
        lastStudiedAt: Date? = nil
    ) {
        self.userId = userId
        self.topicId = topicId
        self.masteryLevel = masteryLevel
        self.questionsAttempted = questionsAttempted
        self.correctAnswers = correctAnswers
        self.lastStudiedAt = lastStudiedAt
    }
}

// MARK: - Study Session Model

struct StudySession: Identifiable {
    let id: UUID
    let topicId: UUID
    let questions: [QuestionEntity]
    var currentQuestionIndex: Int = 0
    var answers: [UUID: UserAnswer] = [:] // questionId -> answer
    let startedAt: Date
    var completedAt: Date?
    
    var currentQuestion: QuestionEntity? {
        guard currentQuestionIndex < questions.count else { return nil }
        return questions[currentQuestionIndex]
    }
    
    var progress: Double {
        guard !questions.isEmpty else { return 0 }
        return Double(currentQuestionIndex) / Double(questions.count)
    }
    
    var isComplete: Bool {
        currentQuestionIndex >= questions.count
    }
    
    var totalScore: Int {
        answers.values.reduce(0) { $0 + $1.pointsEarned }
    }
    
    var maxPossibleScore: Int {
        questions.reduce(0) { $0 + $1.points }
    }
    
    var correctAnswersCount: Int {
        answers.values.filter { $0.isCorrect }.count
    }
    
    var accuracyPercentage: Double {
        guard !questions.isEmpty else { return 0 }
        return Double(correctAnswersCount) / Double(questions.count) * 100
    }
    
    mutating func recordAnswer(_ answer: UserAnswer) {
        answers[answer.questionId] = answer
        currentQuestionIndex += 1
    }
    
    init(
        id: UUID = UUID(),
        topicId: UUID,
        questions: [QuestionEntity],
        currentQuestionIndex: Int = 0,
        startedAt: Date = Date()
    ) {
        self.id = id
        self.topicId = topicId
        self.questions = questions
        self.currentQuestionIndex = currentQuestionIndex
        self.startedAt = startedAt
    }
}

// MARK: - User Answer Model

struct UserAnswer {
    let questionId: UUID
    let selectedChoiceIds: [UUID]?
    let textAnswer: String?
    let isCorrect: Bool
    let pointsEarned: Int
    let answeredAt: Date
    let timeSpent: TimeInterval? // seconds
    
    init(
        questionId: UUID,
        selectedChoiceIds: [UUID]? = nil,
        textAnswer: String? = nil,
        isCorrect: Bool,
        pointsEarned: Int,
        answeredAt: Date = Date(),
        timeSpent: TimeInterval? = nil
    ) {
        self.questionId = questionId
        self.selectedChoiceIds = selectedChoiceIds
        self.textAnswer = textAnswer
        self.isCorrect = isCorrect
        self.pointsEarned = pointsEarned
        self.answeredAt = answeredAt
        self.timeSpent = timeSpent
    }
}

// MARK: - Session Statistics

struct SessionStatistics {
    let session: StudySession
    
    var duration: TimeInterval {
        guard let completedAt = session.completedAt else {
            return Date().timeIntervalSince(session.startedAt)
        }
        return completedAt.timeIntervalSince(session.startedAt)
    }
    
    var durationFormatted: String {
        let minutes = Int(duration) / 60
        let seconds = Int(duration) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
    
    var averageTimePerQuestion: TimeInterval {
        guard session.questions.count > 0 else { return 0 }
        return duration / Double(session.questions.count)
    }
    
    var scorePercentage: Double {
        guard session.maxPossibleScore > 0 else { return 0 }
        return Double(session.totalScore) / Double(session.maxPossibleScore) * 100
    }
    
    var performanceLevel: PerformanceLevel {
        let accuracy = session.accuracyPercentage
        switch accuracy {
        case 90...100: return .excellent
        case 70..<90: return .good
        case 50..<70: return .fair
        default: return .needsWork
        }
    }
    
    enum PerformanceLevel {
        case excellent
        case good
        case fair
        case needsWork
        
        var message: String {
            switch self {
            case .excellent: return "Excellent work! 🎉"
            case .good: return "Good job! Keep it up! 👍"
            case .fair: return "Not bad! Practice makes perfect 📚"
            case .needsWork: return "Keep practicing! You'll get there 💪"
            }
        }
        
        var icon: String {
            switch self {
            case .excellent: return "star.fill"
            case .good: return "checkmark.circle.fill"
            case .fair: return "chart.line.uptrend.xyaxis"
            case .needsWork: return "book.fill"
            }
        }
    }
}
