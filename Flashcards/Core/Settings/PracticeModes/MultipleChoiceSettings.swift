//
//  MultipleChoiceSettings.swift
//  Flashcards
//
//  Created by Denis Svintkov on 21.07.2026.
//

import Foundation

struct MultipleChoiceSettings: Codable, Equatable {
    var isEnabled = true
    var cardsPerSession = Rules.cardsPerSession.defaultValue
    var direction: StudyDirection = .mixed
    var answerOptionCount = Rules.answerOptionCount.defaultValue
}



extension MultipleChoiceSettings {
    enum Rules {
        static let cardsPerSession = IntSettingRules(
            range: 5...50,
            step: 5,
            defaultValue: 20
        )

        static let answerOptionCount = IntSettingRules(
            range: 2...6,
            step: 1,
            defaultValue: 4
        )
    }
}
