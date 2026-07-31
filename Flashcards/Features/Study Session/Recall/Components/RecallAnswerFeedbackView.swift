//
//  RecallAnswerFeedbackView.swift
//  Flashcards
//
//  Created by Denis Svintkov on 31.07.2026.
//

import SwiftUI

struct RecallAnswerFeedback: Equatable {
    let enteredAnswer: String
    let isCorrect: Bool
}



struct RecallAnswerFeedbackView: View {
    let feedback: RecallAnswerFeedback

    private var color: Color {
        feedback.isCorrect ? .green : .red
    }


    // MARK: - Body
    var body: some View {
        VStack(spacing: 4) {
            Label(
                feedback.isCorrect ? "Correct" : "Incorrect",
                systemImage: feedback.isCorrect
                    ? "checkmark.circle.fill"
                    : "xmark.circle.fill"
            )
            .foregroundStyle(color)
            .font(.headline)

            HStack(spacing: 4) {
                Text("Your answer:")
                    .multilineTextAlignment(.center)
                
                Text(feedback.enteredAnswer)
            }
            .font(.subheadline)
            .foregroundStyle(.secondary)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 10)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 12))
        .overlay {
            RoundedRectangle(cornerRadius: 12)
                .stroke(color.opacity(0.45), lineWidth: 1)
        }
    }
}





#Preview("Correct") {
    let card = RecallAnswerFeedback(enteredAnswer: "Beaver", isCorrect: true)
    
    RecallAnswerFeedbackView(feedback: card)
}

#Preview("Incorrect") {
    let card = RecallAnswerFeedback(enteredAnswer: "Mouse", isCorrect: false)
    
    RecallAnswerFeedbackView(feedback: card)
}
