//
//  TextAnswerEvaluation.swift
//  Flashcards
//
//  Created by Denis Svintkov on 04.08.2026.
//

import Foundation

struct TextAnswerEvaluation: Equatable {
    let enteredAnswer: String
    let expectedAnswer: String
    let isCorrect: Bool
}
