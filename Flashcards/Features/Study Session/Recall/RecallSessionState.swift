//
//  RecallSessionState.swift
//  Flashcards
//
//  Created by Denis Svintkov on 30.07.2026.
//

import Foundation
import Observation
import SwiftData

@Observable
@MainActor
final class RecallSessionState {

    struct AnswerCounts {
        var correct = 0
        var incorrect = 0
    }

    private struct ReviewHistoryEntry {
        let cardIndex: Int
        let progressSnapshot: CardProgressSnapshot?
        let result: ReviewResult
    }


    // MARK: - Properties
    let cards: [PracticeSessionCard]
    let progressPolicy: SessionProgressPolicy

    private(set) var currentIndex = 0
    private(set) var isCompleted = false

    private var reviewHistory: [ReviewHistoryEntry] = []
    

    var currentCard: PracticeSessionCard? {
        guard cards.indices.contains(currentIndex) else { return nil }

        return cards[currentIndex]
    }

    var progress: Double {
        guard !cards.isEmpty else { return 0 }
        guard !isCompleted else { return 1 }

        return Double(currentIndex + 1) / Double(cards.count)
    }

    var displayedCardNumber: Int {
        guard !cards.isEmpty else { return 0 }

        return min(currentIndex + 1, cards.count)
    }

    var canUndo: Bool {
        !reviewHistory.isEmpty
    }

    var answerCounts: AnswerCounts {
        reviewHistory.reduce(into: AnswerCounts()) { counts, entry in
            switch entry.result {
            case .good:
                counts.correct += 1
            case .again:
                counts.incorrect += 1
            case .retire:
                break
            }
        }
    }
    
    var summary: SessionSummary {
        let counts = reviewHistory.reduce(
            into: (successful: 0, unsuccessful: 0, ungraded: 0)
        ) { counts, entry in
            switch entry.result {
            case .good:
                counts.successful += 1

            case .again:
                counts.unsuccessful += 1

            case .retire:
                counts.ungraded += 1
            }
        }

        return SessionSummary(
            mode: .recall,
            totalItemCount: reviewHistory.count,
            successfulItemCount: counts.successful,
            unsuccessfulItemCount: counts.unsuccessful,
            ungradedItemCount: counts.ungraded,
            accuracyItemCount: counts.successful + counts.unsuccessful
        )
    }


    // MARK: - Initialization
    init(
        cards: [PracticeSessionCard],
        progressPolicy: SessionProgressPolicy = .scheduledReview
    ) {
        precondition(
            !cards.isEmpty,
            "RecallSessionState requires at least one card"
        )

        self.cards = cards
        self.progressPolicy = progressPolicy
    }


    // MARK: - Public API
    func applyReview(
        _ result: ReviewResult,
        settings: RepetitionSettings,
        modelContext: ModelContext
    ) throws {
        guard let currentCard else { return }

        let progress = currentCard.card.progress
        let updatesProgress = shouldUpdateProgress(for: result)
        let historyEntry = ReviewHistoryEntry(
            cardIndex: currentIndex,
            progressSnapshot: updatesProgress ? progress.makeSnapshot() : nil,
            result: result
        )

        if let progressSnapshot = historyEntry.progressSnapshot {
            ReviewScheduler().apply(
                result,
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

        reviewHistory.append(historyEntry)
        advance()
    }

    func undo(modelContext: ModelContext) throws {
        guard
            let historyEntry = reviewHistory.last,
            cards.indices.contains(historyEntry.cardIndex)
        else {
            return
        }

        if let progressSnapshot = historyEntry.progressSnapshot {
            let progress = cards[historyEntry.cardIndex].card.progress
            let reviewedSnapshot = progress.makeSnapshot()

            progress.restore(from: progressSnapshot)
            progress.card?.deck.updatedAt = .now

            do {
                try modelContext.save()
            } catch {
                progress.restore(from: reviewedSnapshot)
                throw error
            }
        }

        reviewHistory.removeLast()
        currentIndex = historyEntry.cardIndex
        isCompleted = false
    }


    // MARK: - Private Methods
    private func shouldUpdateProgress(for result: ReviewResult) -> Bool {
        switch (progressPolicy, result) {
        case (.scheduledReview, _), (.practiceOnly, .retire):
            true

        case (.practiceOnly, .good), (.practiceOnly, .again):
            false
        }
    }

    private func advance() {
        if currentIndex < cards.count - 1 {
            currentIndex += 1
        } else {
            isCompleted = true
        }
    }
}
