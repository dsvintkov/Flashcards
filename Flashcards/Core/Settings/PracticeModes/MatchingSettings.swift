//
//  MatchingSettings.swift
//  Flashcards
//
//  Created by Denis Svintkov on 21.07.2026.
//

import Foundation

struct MatchingSettings: Codable, Equatable {
    var isEnabled = true
    var cardsPerSession = Rules.cardsPerSession.defaultValue
    var pairsPerRound = Rules.pairsPerRound.defaultValue
}



extension MatchingSettings {
    enum Rules {
        static let cardsPerSession = IntSettingRules(
            range: 6...24,
            step: 1,
            defaultValue: 12
        )
        
        static let pairsPerRound = IntSettingRules(
            range: 3...5,
            step: 1,
            defaultValue: 4
        )
    }
}
