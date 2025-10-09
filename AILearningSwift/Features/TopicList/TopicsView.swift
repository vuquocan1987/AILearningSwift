//
//  TopicsView.swift
//  AILearningSwift
//
//  Updated to work with local database and sync manager
//

import SwiftUI

struct TopicsView: View {
    let user: AppUser
    @StateObject private var viewModel = TopicsViewModel()
    @State private var showingSyncIndicator = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                Group {
                    if viewModel.isLoading {
                        ProgressView("Loading topics...")
                    } else if let error = viewModel.error {
                        ErrorView(error: error) {
                            Task {
                                await viewModel.loadTopics(forceRefresh: true)
                            }
                        }
                    } else if viewModel.topics.isEmpty {
                        EmptyTopicsView {
                            Task {
                                await viewModel.loadTopics(forceRefresh: true)
                            }
                        }
                    } else {
                        TopicsListView(
                            topics: viewModel.rootTopics,
                            allTopics: viewModel.topics
                        )
                    }
                }
                
                // Sync indicator overlay
                if showingSyncIndicator {
                    VStack {
                        HStack {
                            ProgressView()
                                .controlSize(.small)
                            Text("Syncing...")
                                .font(.caption)
                        }
                        .padding(8)
                        .background(.ultraThinMaterial)
                        .cornerRadius(8)
                        Spacer()
                    }
                    .padding(.top, 8)
                }
            }
            .navigationTitle("Topics")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Menu {
                        Button(action: {
                            Task {
                                await viewModel.loadTopics(forceRefresh: true)
                            }
                        }) {
                            Label("Refresh", systemImage: "arrow.clockwise")
                        }
                        
                        Button(action: {
                            Task {
                                await viewModel.prefetchAllData()
                            }
                        }) {
                            Label("Download All", systemImage: "arrow.down.circle")
                        }
                        
                        Divider()
                        
                        if let lastSync = viewModel.lastSyncDate {
                            Text("Last synced: \(lastSync.formatted(.relative(presentation: .named)))")
                                .font(.caption)
                        }
                    } label: {
                        Image(systemName: "ellipsis.circle")
                    }
                }
            }
            .refreshable {
                await viewModel.loadTopics(forceRefresh: true)
            }
        }
        .task {
            await viewModel.loadTopics()
        }
        .onChange(of: viewModel.isSyncing) { _, newValue in
            withAnimation {
                showingSyncIndicator = newValue
            }
        }
    }
}

// MARK: - Topics List View

struct TopicsListView: View {
    let topics: [Topic]
    let allTopics: [Topic]
    
    var body: some View {
        List {
            ForEach(topics) { topic in
                TopicRowView(topic: topic, allTopics: allTopics)
            }
        }
        .listStyle(.insetGrouped)
    }
}

// MARK: - Topic Row View

struct TopicRowView: View {
    let topic: Topic
    let allTopics: [Topic]
    
    var childTopics: [Topic] {
        allTopics.filter { $0.parentId == topic.id }
            .sorted { $0.sortOrder < $1.sortOrder }
    }
    
    var body: some View {
        if childTopics.isEmpty {
            // Leaf topic - navigate to questions
            NavigationLink(destination: StudySessionView(topic: topic)) {
                TopicContentView(topic: topic, isLeaf: true)
            }
        } else {
            // Parent topic - shows children
            DisclosureGroup {
                ForEach(childTopics) { child in
                    TopicRowView(topic: child, allTopics: allTopics)
                }
            } label: {
                TopicContentView(topic: topic, isLeaf: false)
            }
        }
    }
}

// MARK: - Topic Content View

struct TopicContentView: View {
    let topic: Topic
    let isLeaf: Bool
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            // Icon
            Image(systemName: isLeaf ? "doc.text" : "folder")
                .font(.title3)
                .foregroundStyle(isLeaf ? .blue : .orange)
                .frame(width: 32)
            
            // Content
            VStack(alignment: .leading, spacing: 4) {
                Text(topic.name)
                    .font(.headline)
                    .foregroundStyle(.primary)
                
                if let description = topic.description {
                    Text(description)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                        .lineLimit(2)
                }
            }
            
            Spacer()
            
            // Chevron for leaf topics
            if isLeaf {
                Image(systemName: "chevron.right")
                    .font(.caption)
                    .foregroundStyle(.tertiary)
            }
        }
        .padding(.vertical, 4)
    }
}

// MARK: - Error View

struct ErrorView: View {
    let error: String
    let retry: () -> Void
    
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "exclamationmark.triangle.fill")
                .font(.system(size: 60))
                .foregroundStyle(.orange)
            
            VStack(spacing: 8) {
                Text("Error Loading Topics")
                    .font(.title2)
                    .fontWeight(.semibold)
                
                Text(error)
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
                    .padding(.horizontal)
            }
            
            Button(action: retry) {
                Label("Try Again", systemImage: "arrow.clockwise")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
                    .background(.blue)
                    .cornerRadius(10)
            }
        }
        .padding()
    }
}

// MARK: - Empty Topics View

struct EmptyTopicsView: View {
    let refresh: () -> Void
    
    var body: some View {
        VStack(spacing: 20) {
            Image(systemName: "tray.fill")
                .font(.system(size: 60))
                .foregroundStyle(.secondary)
            
            VStack(spacing: 8) {
                Text("No Topics Found")
                    .font(.title2)
                    .fontWeight(.semibold)
                
                Text("Topics haven't been synced yet.\nPull down to refresh or tap below.")
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            
            Button(action: refresh) {
                Label("Sync Topics", systemImage: "arrow.triangle.2.circlepath")
                    .font(.headline)
                    .foregroundStyle(.white)
                    .padding(.horizontal, 24)
                    .padding(.vertical, 12)
                    .background(.blue)
                    .cornerRadius(10)
            }
        }
        .padding()
    }
}



// MARK: - Preview

#Preview {
    TopicsView(user: AppUser(
        id: UUID(),
        userName: "An Vu",
        email: "Vuquocan1987@gmail.com"
    ))
}

// MARK: - Placeholder for QuestionListView

struct QuestionListView: View {
    let topic: Topic
    @StateObject private var viewModel = QuestionListViewModel()
    
    var body: some View {
        VStack {
            if viewModel.isLoading {
                ProgressView("Loading questions...")
            } else if let error = viewModel.error {
                VStack(spacing: 16) {
                    Image(systemName: "exclamationmark.triangle")
                        .font(.largeTitle)
                        .foregroundStyle(.orange)
                    Text("Error loading questions")
                        .font(.headline)
                    Text(error)
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    Button("Retry") {
                        Task {
                            await viewModel.loadQuestions(for: topic.id)
                        }
                    }
                }
            } else if viewModel.questions.isEmpty {
                VStack(spacing: 16) {
                    Image(systemName: "questionmark.circle")
                        .font(.largeTitle)
                        .foregroundStyle(.secondary)
                    Text("No questions found")
                        .font(.headline)
                    Text("This topic doesn't have any questions yet.")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            } else {
                List(viewModel.questions) { question in
                    VStack(alignment: .leading, spacing: 8) {
                        Text(question.questionText)
                            .font(.body)
                        
                        HStack {
                            Text(question.questionType)
                                .font(.caption)
                                .foregroundStyle(.secondary)
                            
                            Spacer()
                            
                            Text("\(question.points) pts")
                                .font(.caption)
                                .foregroundStyle(.blue)
                            
                            Text("Level \(question.difficultyLevel)")
                                .font(.caption)
                                .foregroundStyle(.orange)
                        }
                    }
                    .padding(.vertical, 4)
                }
            }
        }
        .navigationTitle(topic.name)
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await viewModel.loadQuestions(for: topic.id)
        }
    }
}

@MainActor
class QuestionListViewModel: ObservableObject {
    @Published var questions: [QuestionEntity] = []
    @Published var isLoading = false
    @Published var error: String?
    
    private let syncManager = DataSyncManager.shared
    
    func loadQuestions(for topicId: UUID) async {
        isLoading = true
        error = nil
        
        do {
            questions = try await syncManager.syncQuestions(forTopicId: topicId, forceRefresh: false)
            isLoading = false
        } catch {
            self.error = error.localizedDescription
            isLoading = false
        }
    }
}
