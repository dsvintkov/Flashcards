//
//  RecallSettings.swift
//  Flashcards
//
//  Created by Denis Svintkov on 21.07.2026.
//

import Foundation

struct RecallSettings: Codable, Equatable {
    var cardsPerSession = Rules.cardsPerSession.defaultValue
    var direction: StudyDirection = .mixed
}



extension RecallSettings {
    enum Rules {
        static let cardsPerSession = IntSettingRules(
            range: 5...50,
            step: 5,
            defaultValue: 20
        )
    }
}
