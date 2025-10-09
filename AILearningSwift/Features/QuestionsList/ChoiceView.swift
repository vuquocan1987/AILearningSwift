//
//  ChoiceView.swift
//  AILearningSwift
//
//  Created by Vu Quoc An on 7.10.2025.
//

import SwiftUI

struct ChoicesView: View {
    let choices: [ChoiceEntity]
    let questionType: String
    @Binding var selectedChoices: Set<UUID>
    
    private var sortedChoices: [ChoiceEntity] {
        choices.sorted { $0.sortOrder < $1.sortOrder }
    }
    
    private var isMultipleChoice: Bool {
        questionType == "multiple_choice"
    }
    
    var body: some View {
        VStack(spacing: 12) {
            ForEach(sortedChoices, id: \.id) { choice in
                ChoiceButton(
                    choice: choice,
                    isSelected: selectedChoices.contains(choice.id),
                    isMultipleChoice: isMultipleChoice
                ) {
                    toggleChoice(choice.id)
                }
            }
        }
        .padding()
    }
    
    private func toggleChoice(_ id: UUID) {
        if isMultipleChoice {
            if selectedChoices.contains(id) {
                selectedChoices.remove(id)
            } else {
                selectedChoices.insert(id)
            }
        } else {
            // Single choice - replace selection
            selectedChoices = [id]
        }
    }
}

// MARK: - Choice Button

struct ChoiceButton: View {
    let choice: ChoiceEntity
    let isSelected: Bool
    let isMultipleChoice: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            HStack(spacing: 16) {
                // Selection indicator
                SelectionIndicator(
                    isSelected: isSelected,
                    isMultipleChoice: isMultipleChoice
                )
                
                // Choice text
                Text(choice.choiceText)
                    .font(.body)
                    .foregroundStyle(.primary)
                    .multilineTextAlignment(.leading)
                
                Spacer()
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 12)
                    .fill(isSelected ? Color.blue.opacity(0.1) : Color(.systemGray6))
            )
            .overlay(
                RoundedRectangle(cornerRadius: 12)
                    .stroke(isSelected ? Color.blue : Color.clear, lineWidth: 2)
            )
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Selection Indicator

struct SelectionIndicator: View {
    let isSelected: Bool
    let isMultipleChoice: Bool
    
    var body: some View {
        ZStack {
            if isMultipleChoice {
                // Checkbox
                RoundedRectangle(cornerRadius: 4)
                    .stroke(isSelected ? Color.blue : Color.gray.opacity(0.3), lineWidth: 2)
                    .frame(width: 24, height: 24)
                
                if isSelected {
                    Image(systemName: "checkmark")
                        .font(.caption)
                        .fontWeight(.bold)
                        .foregroundStyle(.blue)
                }
            } else {
                // Radio button
                Circle()
                    .stroke(isSelected ? Color.blue : Color.gray.opacity(0.3), lineWidth: 2)
                    .frame(width: 24, height: 24)
                
                if isSelected {
                    Circle()
                        .fill(Color.blue)
                        .frame(width: 14, height: 14)
                }
            }
        }
    }
}

// MARK: - Preview

#Preview {
    ChoicesView(
        choices: [
            ChoiceEntity(
                id: UUID(),
                questionId: UUID(),
                choiceText: "Option A",
                isCorrect: true,
                sortOrder: 0
            ),
            ChoiceEntity(
                id: UUID(),
                questionId: UUID(),
                choiceText: "Option B",
                isCorrect: false,
                sortOrder: 1
            ),
            ChoiceEntity(
                id: UUID(),
                questionId: UUID(),
                choiceText: "Option C",
                isCorrect: false,
                sortOrder: 2
            )
        ],
        questionType: "single_choice",
        selectedChoices: .constant([])
    )
    .padding()
}
