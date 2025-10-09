//
//  StudyViewModel.swift
//  AILearningSwift
//
//  Created by Vu Quoc An on 7.10.2025.
//



import Foundation

@MainActor
class StudyViewModel: ObservableObject {
    @Published var session: StudySession?
    @Published var isLoading = false
    @Published var error: String?
    @Published var showingResults = false
    
    private let syncManager = DataSyncManager.shared
    private let database = DatabaseManager.shared
    private var strategy: QuestionSelectionStrategy = RandomSelectionStrategy()
    
    // MARK: - Session Management
    
    func startSession(
        for topic: Topic,
        questionCount: Int = 10,
        strategy: QuestionSelectionStrategy? = nil
    ) async {
        isLoading = true
        error = nil
        
        do {
            if let strategy = strategy {
                self.strategy = strategy
            }
            
            let questions = try await syncManager.syncQuestions(
                forTopicId: topic.id,
                forceRefresh: false
            )
            
            guard !questions.isEmpty else {
                error = "No questions available for this topic"
                isLoading = false
                return
            }
            
            let selectedQuestions = try await self.strategy.selectQuestions(
                from: questions,
                userProgress: nil,
                count: min(questionCount, questions.count)
            )
            
            session = StudySession(
                topicId: topic.id,
                questions: selectedQuestions
            )
            
            isLoading = false
        } catch {
            self.error = error.localizedDescription
            isLoading = false
        }
    }
    
    // MARK: - Answer Submission
    
    func submitAnswer(
        choiceIds: [UUID]? = nil,
        textAnswer: String? = nil
    ) {
        guard var currentSession = session,
              let question = currentSession.currentQuestion else {
            return
        }
        
        let isCorrect = checkAnswer(
            question: question,
            choiceIds: choiceIds,
            textAnswer: textAnswer
        )
        
        let pointsEarned = isCorrect ? question.points : 0
        
        let answer = UserAnswer(
            questionId: question.id,
            selectedChoiceIds: choiceIds,
            textAnswer: textAnswer,
            isCorrect: isCorrect,
            pointsEarned: pointsEarned
        )
        
        currentSession.recordAnswer(answer)
        
        if currentSession.isComplete {
            currentSession.completedAt = Date()
            showingResults = true
        }
        
        session = currentSession
    }
    
    // MARK: - Answer Checking
    
    private func checkAnswer(
        question: QuestionEntity,
        choiceIds: [UUID]?,
        textAnswer: String?
    ) -> Bool {
        if let choices = question.choices, !choices.isEmpty {
            guard let selectedIds = choiceIds else { return false }
            let correctIds = choices.filter { $0.isCorrect }.map { $0.id }
            return Set(selectedIds) == Set(correctIds)
        } else if let correctAnswers = question.correctAnswers, !correctAnswers.isEmpty {
            guard let userText = textAnswer?.trimmingCharacters(in: .whitespacesAndNewlines) else {
                return false
            }
            
            return correctAnswers.contains { answer in
                if answer.isExactMatch {
                    if answer.isCaseSensitive {
                        return userText == answer.answerText
                    } else {
                        return userText.lowercased() == answer.answerText.lowercased()
                    }
                } else {
                    if answer.isCaseSensitive {
                        return userText.contains(answer.answerText)
                    } else {
                        return userText.lowercased().contains(answer.answerText.lowercased())
                    }
                }
            }
        }
        
        return false
    }
    
    // MARK: - Session Control
    
    func endSession() {
        session = nil
        showingResults = false
    }
    
    func retrySession() {
        guard let currentSession = session else { return }
        
        session = StudySession(
            topicId: currentSession.topicId,
            questions: currentSession.questions.shuffled()
        )
        
        showingResults = false
    }
    
    var sessionStatistics: SessionStatistics? {
        guard let session = session else { return nil }
        return SessionStatistics(session: session)
    }
}
