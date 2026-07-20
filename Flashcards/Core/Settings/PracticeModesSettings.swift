//
//  PracticeModesSettings.swift
//  Flashcards
//
//  Created by Denis Svintkov on 20.07.2026.
//

import Foundation

struct PracticeModesSettings: Codable, Equatable {
    var recall = RecallSettings()
    var typing = TypingSettings()
    var matching = MatchingSettings()
    var multipleChoice = MultipleChoiceSettings()
}



struct RecallSettings: Codable, Equatable {
    var cardsPerSession = 20
    var direction: StudyDirection = .mixed
}

struct TypingSettings: Codable, Equatable {
    var isEnabled = true
    var cardsPerSession = 15
    var direction: StudyDirection = .frontToBack
}

struct MatchingSettings: Codable, Equatable {
    var isEnabled = true
    var cardsPerSession = 12
    var pairsPerRound = 6
}

struct MultipleChoiceSettings: Codable, Equatable {
    var isEnabled = true
    var cardsPerSession = 20
    var direction: StudyDirection = .mixed
    var answerOptionCount = 4
}



enum StudyDirection: String, Codable, CaseIterable, Identifiable {
    case frontToBack = "Front → Back"
    case backToFront = "Back → Front"
    case mixed = "Mixed"

    var id: Self { self }
}
