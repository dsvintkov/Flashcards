//
//  PracticeSessionProvider.swift
//  Flashcards
//
//  Created by Denis Svintkov on 03.08.2026.
//

import Foundation
import SwiftData

@MainActor
struct PracticeSessionProvider {

    // MARK: - Public API
    func readySessionCards(
        for mode: PracticeMode,
        settings: PracticeModesSettings,
        repeatMastered: Bool,
        modelContext: ModelContext,
        at date: Date = .now
    ) throws -> [PracticeSessionCard] {
        let readyCards = try fetchReadyCards(
            repeatMastered: repeatMastered,
            modelContext: modelContext,
            at: date
        )
        let selectedCards = SessionCardSelector().select(
            from: readyCards,
            count: settings.cardsPerSession(for: mode)
        )

        return sessionCards(
            from: selectedCards,
            for: mode,
            settings: settings
        )
    }

    func sessionCards(
        from cards: [Card],
        for mode: PracticeMode,
        settings: PracticeModesSettings
    ) -> [PracticeSessionCard] {
        let direction = settings.direction(for: mode)

        return cards.map { card in
            PracticeSessionCard(
                card: card,
                initialSide: direction?.resolveInitialSide() ?? .front
            )
        }
    }


    // MARK: - Private Methods
    private func fetchReadyCards(
        repeatMastered: Bool,
        modelContext: ModelContext,
        at date: Date
    ) throws -> [Card] {
        let distantPast = Date.distantPast

        let predicate = #Predicate<Card> { card in
            card.progress.retiredAt == nil &&
            (
                card.progress.totalReviews == 0 ||
                (
                    (card.progress.masteredAt == nil || repeatMastered) &&
                    (card.progress.nextReviewAt ?? distantPast) <= date
                )
            )
        }

        return try modelContext.fetch(
            FetchDescriptor<Card>(predicate: predicate)
        )
    }
}
