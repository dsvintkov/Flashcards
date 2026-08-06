//
//  TypingAnswerFeedbackView.swift
//  Flashcards
//
//  Created by Codex on 06.08.2026.
//

import SwiftUI

struct TypingAnswerFeedbackView: View {

    // MARK: - Properties
    let evaluation: TextAnswerEvaluation

    private var color: Color {
        evaluation.isCorrect ? .green : .red
    }


    // MARK: - Body
    var body: some View {
        HStack(spacing: 12) {
            Image(
                systemName: evaluation.isCorrect
                    ? "checkmark.circle.fill"
                    : "xmark.circle.fill"
            )
            .font(.title2)
            .foregroundStyle(color)

            VStack(alignment: .leading, spacing: 3) {
                Text(evaluation.isCorrect ? "Correct" : "Not quite")
                    .font(.headline)

                if evaluation.isCorrect {
                    Text("Your answer matches the expected answer.")
                        .font(.subheadline)
                        .foregroundStyle(.secondary)
                } else {
                    (
                        Text("Expected answer: ") +
                        Text(evaluation.expectedAnswer).bold()
                    )
                    .font(.subheadline)
                    .foregroundStyle(.secondary)
                }
            }

            Spacer(minLength: 0)
        }
        .padding(.horizontal, 16)
        .padding(.vertical, 12)
        .background(
            color.opacity(0.12),
            in: RoundedRectangle(cornerRadius: 16)
        )
        .overlay {
            RoundedRectangle(cornerRadius: 16)
                .strokeBorder(color.opacity(0.35), lineWidth: 1)
        }
    }
}





#Preview("Correct") {
    TypingAnswerFeedbackView(
        evaluation: TextAnswerEvaluation(
            enteredAnswer: "Resilient",
            expectedAnswer: "Resilient",
            isCorrect: true
        )
    )
    .padding()
}

#Preview("Incorrect") {
    TypingAnswerFeedbackView(
        evaluation: TextAnswerEvaluation(
            enteredAnswer: "Strong",
            expectedAnswer: "Resilient",
            isCorrect: false
        )
    )
    .padding()
}
