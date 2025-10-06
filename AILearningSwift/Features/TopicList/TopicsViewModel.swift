//
//  TopicsViewModel.swift
//  AILearningSwift
//
//  Created by Vu Quoc An on 2.10.2025.
//

import Foundation

// MARK: - Updated Topics ViewModel

@MainActor
class TopicsViewModel: ObservableObject {
    @Published var topics: [Topic] = []
    @Published var isLoading = false
    @Published var isSyncing = false
    @Published var error: String?
    @Published var lastSyncDate: Date?
    
    private let syncManager = DataSyncManager.shared
    private let database = DatabaseManager.shared
    
    var rootTopics: [Topic] {
        topics.filter { $0.parentId == nil }
            .sorted { $0.sortOrder < $1.sortOrder }
    }
    
    func loadTopics(forceRefresh: Bool = false) async {
        // Only show loading spinner on initial load
        if topics.isEmpty {
            isLoading = true
        } else {
            isSyncing = true
        }
        
        error = nil
        
        do {
            topics = try await syncManager.getTopics(forceRefresh: forceRefresh)
            lastSyncDate = try? database.getLastSyncDate()
            isLoading = false
            isSyncing = false
        } catch {
            self.error = error.localizedDescription
            isLoading = false
            isSyncing = false
            
            // Try to load from local database even if sync failed
            if let localTopics = try? database.fetchAllTopics(), !localTopics.isEmpty {
                topics = localTopics
                self.error = "Using offline data. Sync failed: \(error.localizedDescription)"
            }
        }
    }
    
    func prefetchAllData() async {
        isSyncing = true
        
        do {
            try await syncManager.prefetchAllData()
            topics = try await syncManager.getTopics(forceRefresh: false)
            lastSyncDate = try? database.getLastSyncDate()
        } catch {
            self.error = "Prefetch failed: \(error.localizedDescription)"
        }
        
        isSyncing = false
    }
    
    func clearCache() async {
        do {
            try database.clearAllData()
            topics = []
            lastSyncDate = nil
        } catch {
            self.error = "Failed to clear cache: \(error.localizedDescription)"
        }
    }
}
