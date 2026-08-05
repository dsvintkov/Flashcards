//
//  TypingSessionState.swift
//  Flashcards
//
//  Created by Denis Svintkov on 05.08.2026.
//

import Foundation
import Observation
import SwiftData

@MainActor
@Observable
final class TypingSessionState {

    // MARK: - Properties
    let cards: [PracticeSessionCard]

    private(set) var currentIndex = 0


    var currentCard: PracticeSessionCard? {
        guard cards.indices.contains(currentIndex) else { return nil }

        return cards[currentIndex]
    }

    var displayedCardNumber: Int {
        guard !cards.isEmpty else { return 0 }

        return min(currentIndex + 1, cards.count)
    }

    var progress: Double {
        guard !cards.isEmpty else { return 0 }

        return Double(currentIndex + 1) / Double(cards.count)
    }


    // MARK: - Initialization
    init(cards: [PracticeSessionCard]) {
        self.cards = cards
    }

}
