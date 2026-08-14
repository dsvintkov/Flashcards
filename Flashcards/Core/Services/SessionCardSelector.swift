//
//  SessionCardSelector.swift
//  Flashcards
//
//  Created by Denis Svintkov on 28.07.2026.
//

import Foundation

struct PracticeSessionCard: Identifiable {
    let card: Card
    let initialSide: FlashcardSide

    var id: UUID { card.id }

    var expectedTextAnswer: String {
        switch initialSide {
        case .front:
            card.back
        case .back:
            card.front
        }
    }

    var allowsOmittingLeadingTo: Bool {
        initialSide == .back
    }
}



@MainActor
struct SessionCardSelector {

    // MARK: - Public API
    func select(from readyCards: [Card], count: Int) -> [Card] {
        let requestedCount = max(0, count)

        return Array(readyCards.shuffled().prefix(requestedCount))
    }
    
}
