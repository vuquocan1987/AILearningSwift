//
//  SessionResultsView.swift
//  AILearningSwift
//
//  Created by Vu Quoc An on 7.10.2025.
//

import SwiftUI

struct SessionResultsView: View {
    let session: StudySession
    let onDismiss: () -> Void
    let onRetry: () -> Void
    
    private var stats: SessionStatistics {
        SessionStatistics(session: session)
    }
    
    var body: some View {
        ScrollView {
            VStack(spacing: 24) {
                // Overall score
                OverallScoreView(stats: stats)
                
                // Statistics
                StatisticsGrid(stats: stats)
                
                // Performance message
                PerformanceMessageView(stats: stats)
                
                // Question review
                QuestionReviewSection(session: session)
                
                // Action buttons
                ActionButtonsView(
                    onRetry: onRetry,
                    onDismiss: onDismiss
                )
            }
            .padding(.vertical)
        }
        .navigationBarBackButtonHidden(true)
    }
}

// MARK: - Overall Score View

struct OverallScoreView: View {
    let stats: SessionStatistics
    
    private var percentage: Double {
        stats.session.accuracyPercentage
    }
    
    private var correctCount: Int {
        stats.session.correctAnswersCount
    }
    
    var body: some View {
        VStack(spacing: 16) {
            Image(systemName: percentage >= 70 ? "checkmark.circle.fill" : "exclamationmark.circle.fill")
                .font(.system(size: 60))
                .foregroundStyle(percentage >= 70 ? .green : .orange)
            
            Text("\(Int(percentage))%")
                .font(.system(size: 48, weight: .bold))
            
            Text("\(correctCount) of \(stats.session.questions.count) correct")
                .font(.title3)
                .foregroundStyle(.secondary)
        }
        .padding()
    }
}

// MARK: - Statistics Grid

struct StatisticsGrid: View {
    let stats: SessionStatistics
    
    var body: some View {
        HStack(spacing: 16) {
            StatBox(
                title: "Score",
                value: "\(stats.session.totalScore)/\(stats.session.maxPossibleScore)"
            )
            
            StatBox(
                title: "Time",
                value: stats.durationFormatted
            )
            
            StatBox(
                title: "Avg/Q",
                value: formatAverageTime(stats.averageTimePerQuestion)
            )
        }
        .padding(.horizontal)
    }
    
    private func formatAverageTime(_ seconds: TimeInterval) -> String {
        if seconds < 60 {
            return String(format: "%.0fs", seconds)
        } else {
            let minutes = Int(seconds) / 60
            let secs = Int(seconds) % 60
            return String(format: "%d:%02d", minutes, secs)
        }
    }
}

struct StatBox: View {
    let title: String
    let value: String
    
    var body: some View {
        VStack(spacing: 4) {
            Text(value)
                .font(.title3)
                .fontWeight(.semibold)
            Text(title)
                .font(.caption)
                .foregroundStyle(.secondary)
        }
        .frame(maxWidth: .infinity)
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
    }
}

// MARK: - Performance Message View

struct PerformanceMessageView: View {
    let stats: SessionStatistics
    
    var body: some View {
        VStack(spacing: 8) {
            Image(systemName: stats.performanceLevel.icon)
                .font(.system(size: 32))
                .foregroundStyle(.blue)
            
            Text(stats.performanceLevel.message)
                .font(.headline)
                .multilineTextAlignment(.center)
        }
        .padding()
        .frame(maxWidth: .infinity)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.blue.opacity(0.1))
        )
        .padding(.horizontal)
    }
}

// MARK: - Question Review Section

struct QuestionReviewSection: View {
    let session: StudySession
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Question Review")
                .font(.title2)
                .fontWeight(.bold)
                .padding(.horizontal)
            
            ForEach(Array(session.questions.enumerated()), id: \.element.id) { index, question in
                QuestionResultRow(
                    questionNumber: index + 1,
                    question: question,
                    answer: session.answers[question.id]
                )
            }
        }
    }
}

struct QuestionResultRow: View {
    let questionNumber: Int
    let question: QuestionEntity
    let answer: UserAnswer?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: answer?.isCorrect == true ? "checkmark.circle.fill" : "xmark.circle.fill")
                    .foregroundStyle(answer?.isCorrect == true ? .green : .red)
                
                Text("Question \(questionNumber)")
                    .font(.headline)
                
                Spacer()
                
                if let answer = answer {
                    Text("\(answer.pointsEarned)/\(question.points) pts")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            
            Text(question.questionText)
                .font(.subheadline)
                .foregroundStyle(.secondary)
                .lineLimit(2)
        }
        .padding()
        .background(Color(.systemGray6))
        .cornerRadius(12)
        .padding(.horizontal)
    }
}

// MARK: - Action Buttons View

struct ActionButtonsView: View {
    let onRetry: () -> Void
    let onDismiss: () -> Void
    
    var body: some View {
        VStack(spacing: 12) {
            Button(action: onRetry) {
                Label("Try Again", systemImage: "arrow.clockwise")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.orange)
                    .cornerRadius(12)
            }
            
            Button(action: onDismiss) {
                Text("Back to Topics")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.blue)
                    .cornerRadius(12)
            }
        }
        .padding()
    }
}

// MARK: - Preview

#Preview {
    NavigationView {
        SessionResultsView(
            session: StudySession(
                topicId: UUID(),
                questions: []
            ),
            onDismiss: {},
            onRetry: {}
        )
    }
}
