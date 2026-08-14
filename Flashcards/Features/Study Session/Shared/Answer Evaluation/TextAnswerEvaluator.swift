//
//  TextAnswerEvaluator.swift
//  Flashcards
//
//  Created by Denis Svintkov on 04.08.2026.
//

import Foundation

enum TextAnswerEvaluator {
    static func evaluate(
        enteredAnswer: String,
        expectedAnswer: String,
        allowsOmittingLeadingTo: Bool = false
    ) -> TextAnswerEvaluation {
        let normalizedEnteredAnswer = normalize(enteredAnswer)
        let normalizedExpectedAnswer = normalize(expectedAnswer)
        let answerWithoutLeadingTo = allowsOmittingLeadingTo
            ? removingLeadingTo(from: normalizedExpectedAnswer)
            : nil

        return TextAnswerEvaluation(
            enteredAnswer: enteredAnswer,
            expectedAnswer: expectedAnswer,
            isCorrect: normalizedEnteredAnswer == normalizedExpectedAnswer
                || normalizedEnteredAnswer == answerWithoutLeadingTo
        )
    }


    // MARK: - Helpers
    private static func normalize(_ text: String) -> String {
        text
            .trimmingCharacters(in: .whitespacesAndNewlines)
            .folding(
                options: [.caseInsensitive, .diacriticInsensitive],
                locale: .current
            )
    }

    private static func removingLeadingTo(from text: String) -> String? {
        let parts = text.split(
            maxSplits: 1,
            whereSeparator: { $0.isWhitespace }
        )

        guard parts.count == 2, parts[0] == "to" else {
            return nil
        }

        return String(parts[1])
    }
}
