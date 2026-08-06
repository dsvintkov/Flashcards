//
//  TypingAnswerFeedbackView.swift
//  Flashcards
//
//  Created by Codex on 06.08.2026.
//

import SwiftUI

struct TypingAnswerFeedbackView: View {

    // MARK: - Properties
    let outcome: TypingAttemptOutcome

    private var color: Color {
        switch outcome {
        case .correct(_):
            .green
        case .incorrect(_):
            .red
        case .revealed(_):
            .orange
        }
    }

    private var systemImage: String {
        switch outcome {
        case .correct(_):
            "checkmark.circle.fill"
        case .incorrect(_):
            "xmark.circle.fill"
        case .revealed(_):
            "eye.circle.fill"
        }
    }

    private var title: LocalizedStringKey {
        switch outcome {
        case .correct(_):
            "Correct"
        case .incorrect(_):
            "Not quite"
        case .revealed(_):
            "Answer revealed"
        }
    }


    // MARK: - Body
    var body: some View {
        HStack(spacing: 12) {
            Image(systemName: systemImage)
            .font(.title2)
            .foregroundStyle(color)

            VStack(alignment: .leading, spacing: 3) {
                Text(title)
                    .font(.headline)

                Group {
                    switch outcome {
                    case .correct(_):
                        Text("Your answer matches the expected answer.")

                    case let .incorrect(evaluation):
                        (
                            Text("Expected answer: ") +
                            Text(evaluation.expectedAnswer).bold()
                        )

                    case .revealed(_):
                        Text("Review it before continuing.")
                    }
                }
                .font(.subheadline)
                .foregroundStyle(.secondary)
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
        outcome: .correct(
            TextAnswerEvaluation(
                enteredAnswer: "Resilient",
                expectedAnswer: "Resilient",
                isCorrect: true
            )
        )
    )
    .padding()
}

#Preview("Incorrect") {
    TypingAnswerFeedbackView(
        outcome: .incorrect(
            TextAnswerEvaluation(
                enteredAnswer: "Strong",
                expectedAnswer: "Resilient",
                isCorrect: false
            )
        )
    )
    .padding()
}

#Preview("Revealed") {
    TypingAnswerFeedbackView(
        outcome: .revealed(expectedAnswer: "Resilient")
    )
    .padding()
}
