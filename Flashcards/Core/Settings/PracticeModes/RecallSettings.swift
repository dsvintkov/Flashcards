//
//  RecallSettings.swift
//  Flashcards
//
//  Created by Denis Svintkov on 21.07.2026.
//

import Foundation

struct RecallSettings: Codable, Equatable {
    var cardsPerSession = 20
    var direction: StudyDirection = .mixed
}
