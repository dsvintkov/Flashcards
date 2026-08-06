//
//  TypingAttemptOutcome.swift
//  Flashcards
//
//  Created by Codex on 06.08.2026.
//

enum TypingAttemptOutcome: Equatable {
    case correct(TextAnswerEvaluation)
    case incorrect(TextAnswerEvaluation)
    case revealed(expectedAnswer: String)

    var expectedAnswer: String {
        switch self {
        case let .correct(evaluation), let .incorrect(evaluation):
            evaluation.expectedAnswer

        case let .revealed(expectedAnswer):
            expectedAnswer
        }
    }
}
