//
//  MatchingSettings.swift
//  Flashcards
//
//  Created by Denis Svintkov on 21.07.2026.
//

import Foundation

struct MatchingSettings: Codable, Equatable {
    var isEnabled = true
    var cardsPerSession = 12
    var pairsPerRound = 6
}
