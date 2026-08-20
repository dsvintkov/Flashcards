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

    func readySessionCards(
        from cards: [Card],
        for mode: PracticeMode,
        settings: PracticeModesSettings,
        repeatMastered: Bool,
        at date: Date = .now
    ) -> [PracticeSessionCard] {
        let readyCards = readyCards(
            from: cards,
            repeatMastered: repeatMastered,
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

    func readyCards(
        from cards: [Card],
        repeatMastered: Bool,
        at date: Date = .now
    ) -> [Card] {
        cards.filter {
            isReady($0, repeatMastered: repeatMastered, at: date)
        }
    }

    func futureAvailabilityDates(
        from cards: [Card],
        repeatMastered: Bool,
        after date: Date = .now
    ) -> [Date] {
        cards.compactMap { card in
            guard
                let nextReviewAt = scheduledAvailabilityDate(
                    for: card,
                    repeatMastered: repeatMastered
                ),
                nextReviewAt > date
            else {
                return nil
            }

            return nextReviewAt
        }
        .sorted()
    }

    func nextAvailabilityDate(
        among cards: [Card],
        repeatMastered: Bool,
        after date: Date = .now
    ) -> Date? {
        futureAvailabilityDates(
            from: cards,
            repeatMastered: repeatMastered,
            after: date
        ).first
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
    private func isReady(
        _ card: Card,
        repeatMastered: Bool,
        at date: Date
    ) -> Bool {
        let progress = card.progress

        guard progress.retiredAt == nil else { return false }

        if progress.masteredAt == nil, progress.totalReviews == 0 {
            return true
        }

        guard let nextReviewAt = scheduledAvailabilityDate(
            for: card,
            repeatMastered: repeatMastered
        ) else {
            return false
        }

        return nextReviewAt <= date
    }

    private func scheduledAvailabilityDate(
        for card: Card,
        repeatMastered: Bool
    ) -> Date? {
        let progress = card.progress

        guard progress.retiredAt == nil else { return nil }

        if progress.masteredAt != nil {
            guard repeatMastered else { return nil }
        } else {
            guard progress.totalReviews > 0 else { return nil }
        }

        return progress.nextReviewAt
    }

    private func fetchReadyCards(
        repeatMastered: Bool,
        modelContext: ModelContext,
        at date: Date
    ) throws -> [Card] {
        let predicate = #Predicate<Card> { card in
            card.progress.retiredAt == nil
        }

        let activeCards = try modelContext.fetch(
            FetchDescriptor<Card>(predicate: predicate)
        )

        return readyCards(
            from: activeCards,
            repeatMastered: repeatMastered,
            at: date
        )
    }
    
}
