//
//  StudySessionView.swift
//  AILearningSwift
//
//  Created by Vu Quoc An on 7.10.2025.
//

import SwiftUI

struct StudySessionView: View {
    let topic: Topic
    @StateObject private var viewModel = StudyViewModel()
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        Group {
            if viewModel.isLoading {
                ProgressView("Loading questions...")
            } else if let error = viewModel.error {
                VStack(spacing: 20) {
                    Image(systemName: "exclamationmark.triangle.fill")
                        .font(.system(size: 60))
                        .foregroundStyle(.orange)
                    
                    Text("Error")
                        .font(.title2)
                        .fontWeight(.semibold)
                    
                    Text(error)
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                    
                    Button("Try Again") {
                        Task {
                            await viewModel.startSession(for: topic)
                        }
                    }
                    .buttonStyle(.borderedProminent)
                }
            } else if let session = viewModel.session {
                if viewModel.showingResults {
                    SessionResultsView(
                        session: session,
                        onDismiss: {
                            viewModel.endSession()
                            dismiss()
                        },
                        onRetry: {
                            viewModel.retrySession()
                        }
                    )
                } else {
                    QuestionView(
                        session: session,
                        onSubmit: { choiceIds, textAnswer in
                            viewModel.submitAnswer(
                                choiceIds: choiceIds,
                                textAnswer: textAnswer
                            )
                        }
                    )
                }
            } else {
                Button("Start Session") {
                    Task {
                        await viewModel.startSession(for: topic)
                    }
                }
                .buttonStyle(.borderedProminent)
            }
        }
        .navigationTitle(topic.name)
        .navigationBarTitleDisplayMode(.inline)
        .onAppear {  // ← HERE IT IS!
            print("🔴 StudySessionView.onAppear CALLED for: \(topic.name)")
            Task {
                print("🔴 About to call startSession")
                await viewModel.startSession(for: topic)
                print("🔴 startSession completed")
            }
        }  // ← .onAppear ends here
    }
}
