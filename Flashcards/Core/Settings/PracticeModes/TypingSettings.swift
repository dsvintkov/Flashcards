//
//  TypingSettings.swift
//  Flashcards
//
//  Created by Denis Svintkov on 21.07.2026.
//

import Foundation

struct TypingSettings: Codable, Equatable {
    var isEnabled = true
    var cardsPerSession = 15
    var direction: StudyDirection = .frontToBack
}
