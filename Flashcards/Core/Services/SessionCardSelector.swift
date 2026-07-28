//
//  SessionCardSelector.swift
//  Flashcards
//
//  Created by Denis Svintkov on 28.07.2026.
//

import Foundation

@MainActor
struct SessionCardSelector {

    // MARK: - Public API
    func select(
        from cards: [Card],
        count: Int,
        repeatMasteredCards: Bool,
        at date: Date = .now
    ) -> [Card] {
        let requestedCount = max(0, count)

        guard requestedCount > 0 else { return [] }

        let readyCards = cards.filter {
            isReady($0, repeatMasteredCards: repeatMasteredCards, at: date)
        }

        return Array(readyCards.shuffled().prefix(requestedCount))
    }
    
}



// MARK: - Readiness

private extension SessionCardSelector {

    func isReady(_ card: Card, repeatMasteredCards: Bool, at date: Date) -> Bool {
        let progress = card.progress

        switch progress.status {
        case .new:
            return true

        case .inProgress:
            return progress.nextReviewAt.map { $0 <= date } ?? true

        case .mastered:
            guard repeatMasteredCards else { return false }

            return progress.nextReviewAt.map { $0 <= date } ?? true

        case .retired:
            return false
        }
    }
    
}
