//
//  QuestionView.swift
//  AILearningSwift
//
//  Created by Vu Quoc An on 7.10.2025.
//



import SwiftUI

struct QuestionView: View {
    let session: StudySession
    let onSubmit: ([UUID]?, String?) -> Void
    
    @State private var selectedChoices: Set<UUID> = []
    @State private var textAnswer = ""
    
    var currentQuestion: QuestionEntity? {
        session.currentQuestion
    }
    
    var body: some View {
        VStack(spacing: 0) {
            // Progress bar
            ProgressView(value: session.progress)
                .tint(.blue)
            
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    // Question header
                    QuestionHeaderView(
                        questionNumber: session.currentQuestionIndex + 1,
                        totalQuestions: session.questions.count,
                        question: currentQuestion
                    )
                    
                    // Answer area
                    if let question = currentQuestion {
                        if let choices = question.choices, !choices.isEmpty {
                            ChoicesView(
                                choices: choices,
                                questionType: question.questionType,
                                selectedChoices: $selectedChoices
                            )
                        } else {
                            TextAnswerView(answer: $textAnswer)
                        }
                    }
                }
            }
            
            // Submit button
            SubmitButtonView(
                canSubmit: canSubmit,
                onSubmit: submitAnswer
            )
        }
    }
    
    private var canSubmit: Bool {
        guard let question = currentQuestion else { return false }
        
        if let choices = question.choices, !choices.isEmpty {
            return !selectedChoices.isEmpty
        } else {
            return !textAnswer.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty
        }
    }
    
    private func submitAnswer() {
        if let question = currentQuestion, question.choices != nil {
            onSubmit(Array(selectedChoices), nil)
        } else {
            onSubmit(nil, textAnswer)
        }
        
        // Reset for next question
        selectedChoices.removeAll()
        textAnswer = ""
    }
}

// MARK: - Question Header View

struct QuestionHeaderView: View {
    let questionNumber: Int
    let totalQuestions: Int
    let question: QuestionEntity?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Text("Question \(questionNumber) of \(totalQuestions)")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                
                Spacer()
                
                if let question = question {
                    HStack(spacing: 12) {
                        Label("\(question.points) pts", systemImage: "star.fill")
                            .font(.caption)
                            .foregroundStyle(.orange)
                        
                        DifficultyBadge(level: question.difficultyLevel)
                    }
                }
            }
            
            if let question = question {
                Text(question.questionText)
                    .font(.title3)
                    .fontWeight(.semibold)
                    .fixedSize(horizontal: false, vertical: true)
            }
        }
        .padding()
        .background(Color(.systemBackground))
    }
}

// MARK: - Difficulty Badge

struct DifficultyBadge: View {
    let level: Int
    
    private var color: Color {
        switch level {
        case 1: return .green
        case 2: return .blue
        case 3: return .orange
        case 4: return .red
        case 5: return .purple
        default: return .gray
        }
    }
    
    var body: some View {
        Text("Level \(level)")
            .font(.caption2)
            .fontWeight(.semibold)
            .foregroundStyle(.white)
            .padding(.horizontal, 8)
            .padding(.vertical, 4)
            .background(color)
            .cornerRadius(6)
    }
}

// MARK: - Submit Button View

struct SubmitButtonView: View {
    let canSubmit: Bool
    let onSubmit: () -> Void
    
    var body: some View {
        VStack(spacing: 8) {
            Button(action: onSubmit) {
                Text("Submit Answer")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(canSubmit ? Color.blue : Color.gray)
                    .cornerRadius(12)
            }
            .disabled(!canSubmit)
            .padding()
        }
        .background(Color(.systemBackground))
        .shadow(color: .black.opacity(0.1), radius: 10, y: -5)
    }
}

// MARK: - Preview

#Preview {
    QuestionView(
        session: StudySession(
            topicId: UUID(),
            questions: []
        ),
        onSubmit: { _, _ in }
    )
}
