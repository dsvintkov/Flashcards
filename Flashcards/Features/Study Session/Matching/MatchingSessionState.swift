//
//  MatchingSessionState.swift
//  Flashcards
//
//  Created by Codex on 12.08.2026.
//

import Foundation
import Observation
import SwiftData

enum MatchingPairOutcome {
    case matchedFirstTry
    case matchedAfterMistake
}



@MainActor
@Observable
final class MatchingSessionState {

    struct AnswerCounts {
        var matchedFirstTry = 0
        var matchedAfterMistake = 0
    }

    private struct ReviewHistoryEntry {
        let card: PracticeSessionCard
        let outcome: MatchingPairOutcome
    }


    // MARK: - Properties
    let cards: [PracticeSessionCard]
    let pairsPerRound: Int
    let progressPolicy: SessionProgressPolicy
    let rounds: [MatchingRound]

    private(set) var currentRoundIndex = 0
    private(set) var completedPairIDs: Set<UUID> = []
    private(set) var isCompleted = false

    private var mistakenPairIDs: Set<UUID> = []
    private var reviewHistory: [ReviewHistoryEntry] = []

    var currentRound: MatchingRound? {
        guard rounds.indices.contains(currentRoundIndex) else { return nil }

        return rounds[currentRoundIndex]
    }

    var displayedRoundNumber: Int {
        guard !rounds.isEmpty else { return 0 }

        return min(currentRoundIndex + 1, rounds.count)
    }

    var roundProgress: Double {
        guard let currentRound, currentRound.pairCount > 0 else { return 0 }

        return Double(completedPairIDs.count) / Double(currentRound.pairCount)
    }

    var isCurrentRoundCompleted: Bool {
        guard let currentRound else { return false }

        return completedPairIDs == currentRound.pairIDs
    }

    var missedCards: [PracticeSessionCard] {
        reviewHistory.compactMap { entry in
            switch entry.outcome {
            case .matchedAfterMistake:
                entry.card

            case .matchedFirstTry:
                nil
            }
        }
    }

    var answerCounts: AnswerCounts {
        reviewHistory.reduce(into: AnswerCounts()) { counts, entry in
            switch entry.outcome {
            case .matchedFirstTry:
                counts.matchedFirstTry += 1

            case .matchedAfterMistake:
                counts.matchedAfterMistake += 1
            }
        }
    }

    var summary: SessionSummary {
        let counts = answerCounts

        return SessionSummary(
            mode: .matching,
            totalItemCount: reviewHistory.count,
            successfulItemCount: counts.matchedFirstTry,
            unsuccessfulItemCount: counts.matchedAfterMistake,
            ungradedItemCount: 0,
            accuracyItemCount: reviewHistory.count
        )
    }


    // MARK: - Initialization
    init(
        cards: [PracticeSessionCard],
        pairsPerRound: Int,
        progressPolicy: SessionProgressPolicy = .scheduledReview
    ) {
        precondition(
            !cards.isEmpty,
            "MatchingSessionState requires at least one card"
        )

        self.cards = cards
        self.pairsPerRound = max(1, pairsPerRound)
        self.progressPolicy = progressPolicy
        rounds = MatchingRoundFactory.makeRounds(
            from: cards,
            pairsPerRound: pairsPerRound
        )
    }


    // MARK: - Public API
    func recordMistake(between firstPairID: UUID, and secondPairID: UUID) {
        guard
            let currentRound,
            currentRound.pairIDs.contains(firstPairID),
            currentRound.pairIDs.contains(secondPairID),
            firstPairID != secondPairID
        else { return }

        mistakenPairIDs.insert(firstPairID)
        mistakenPairIDs.insert(secondPairID)
    }

    func completePair(
        _ pairID: UUID,
        settings: RepetitionSettings,
        modelContext: ModelContext
    ) throws -> Bool {
        guard
            let currentRound,
            currentRound.pairIDs.contains(pairID),
            !completedPairIDs.contains(pairID),
            let card = cards.first(where: { $0.id == pairID })
        else { return false }

        let outcome: MatchingPairOutcome = mistakenPairIDs.contains(pairID)
            ? .matchedAfterMistake
            : .matchedFirstTry
        let reviewResult = reviewResult(for: outcome)

        try recordAttempt(
            card: card,
            outcome: outcome,
            reviewResult: reviewResult,
            settings: settings,
            modelContext: modelContext
        )

        completedPairIDs.insert(pairID)
        return true
    }

    func advanceRound() {
        guard isCurrentRoundCompleted else { return }

        if currentRoundIndex < rounds.count - 1 {
            currentRoundIndex += 1
            completedPairIDs = []
        } else {
            isCompleted = true
        }
    }


    // MARK: - Private Methods
    private func recordAttempt(
        card: PracticeSessionCard,
        outcome: MatchingPairOutcome,
        reviewResult: ReviewResult,
        settings: RepetitionSettings,
        modelContext: ModelContext
    ) throws {
        let progress = card.card.progress
        let updatesProgress = shouldUpdateProgress(for: reviewResult)
        let progressSnapshot = updatesProgress ? progress.makeSnapshot() : nil

        if let progressSnapshot {
            ReviewScheduler().apply(
                reviewResult,
                to: progress,
                settings: settings
            )

            do {
                try modelContext.save()
            } catch {
                progress.restore(from: progressSnapshot)
                throw error
            }
        }

        reviewHistory.append(
            ReviewHistoryEntry(card: card, outcome: outcome)
        )
    }

    private func reviewResult(
        for outcome: MatchingPairOutcome
    ) -> ReviewResult {
        switch outcome {
        case .matchedFirstTry:
            .good

        case .matchedAfterMistake:
            .again
        }
    }

    private func shouldUpdateProgress(for result: ReviewResult) -> Bool {
        switch (progressPolicy, result) {
        case (.scheduledReview, _), (.practiceOnly, .retire):
            true

        case (.practiceOnly, .good), (.practiceOnly, .again):
            false
        }
    }

}
