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
