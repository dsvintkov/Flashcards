//
//  RecallAnswerInputView.swift
//  Flashcards
//
//  Created by Denis Svintkov on 31.07.2026.
//

import SwiftUI

struct RecallAnswerInputView: View {
    let sessionCard: PracticeSessionCard
    let onSubmit: (String) -> Void
    
    @Environment(\.dismiss) private var dismiss
    @State private var answer = ""
    @FocusState private var isAnswerFocused: Bool
    
    private var prompt: String {
        switch sessionCard.initialSide {
        case .front:
            sessionCard.card.front
        case .back:
            sessionCard.card.back
        }
    }
    
    
    // MARK: - Body
    var body: some View {
        VStack(spacing: 24) {
            Text(prompt)
                .font(.title2)
                .fontWeight(.semibold)
            
            TextField("Enter your answer", text: $answer)
                .textFieldStyle(.roundedBorder)
                .focused($isAnswerFocused)
                .submitLabel(.done)
                .onSubmit(submit)
            
            Button("Check answer", action: submit)
                .buttonStyle(.borderedProminent)
                .disabled(answer.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty)
        }
        .padding(24)
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background {
            Color.clear
                .contentShape(Rectangle())
                .onTapGesture {
                    isAnswerFocused = false
                }
        }
        .task {
            isAnswerFocused = true
        }
    }
    
    
    // MARK: - Private Methods
    private func submit() {
        onSubmit(answer)
        dismiss()
    }
    
}





#Preview {
    let card = PracticeSessionCard(
        card: PreviewSampleData.shared.cards.first!,
        initialSide: .front
    )
    
    RecallAnswerInputView(sessionCard: card) { _ in
        
    }
}
