//
//  TextAnswerView.swift
//  AILearningSwift
//
//  Created by Vu Quoc An on 7.10.2025.
//

import SwiftUI

struct TextAnswerView: View {
    @Binding var answer: String
    @FocusState private var isFocused: Bool
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Your Answer")
                .font(.headline)
            
            ZStack(alignment: .topLeading) {
                // Background
                RoundedRectangle(cornerRadius: 12)
                    .fill(Color(.systemGray6))
                
                // Placeholder
                if answer.isEmpty && !isFocused {
                    Text("Type your answer here...")
                        .foregroundStyle(.secondary)
                        .padding(.horizontal, 12)
                        .padding(.vertical, 16)
                }
                
                // Text Editor
                TextEditor(text: $answer)
                    .frame(minHeight: 150)
                    .padding(8)
                    .scrollContentBackground(.hidden)
                    .focused($isFocused)
                    .onChange(of: answer){
                        oldValue, newValue in
                        print("Debug: New answer: \(newValue) - Old answer: \(oldValue)")
                    }
            }
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isFocused ? Color.blue : Color.clear, lineWidth: 2)
            )
            
            // Character count
            HStack {
                Spacer()
                Text("\(answer.count) characters")
                    .font(.caption)
                    .foregroundStyle(.secondary)
            }
        }
        .padding()
    }
}

// MARK: - Preview

#Preview {
    TextAnswerView(answer: .constant(""))
        .padding()
}
