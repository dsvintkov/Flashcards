//
//  TypingSettings.swift
//  Flashcards
//
//  Created by Denis Svintkov on 21.07.2026.
//

import Foundation

struct TypingSettings: Codable, Equatable {
    var isEnabled = true
    var cardsPerSession = Rules.cardsPerSession.defaultValue
    var direction: StudyDirection = .frontToBack
}



extension TypingSettings {
    enum Rules {
        static let cardsPerSession = IntSettingRules(
            range: 5...30,
            step: 1,
            defaultValue: 15
        )
    }
}
