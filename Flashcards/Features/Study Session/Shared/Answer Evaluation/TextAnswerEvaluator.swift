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
        expectedAnswer: String
    ) -> TextAnswerEvaluation {
        TextAnswerEvaluation(
            enteredAnswer: enteredAnswer,
            expectedAnswer: expectedAnswer,
            isCorrect: normalize(enteredAnswer) == normalize(expectedAnswer)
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
}
