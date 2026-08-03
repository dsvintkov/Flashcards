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
        let progressSnapshot: CardProgressSnapshot
        let result: ReviewResult
    }


    // MARK: - Properties
    let cards: [PracticeSessionCard]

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
            ungradedItemCount: counts.ungraded
        )
    }


    // MARK: - Initialization
    init(cards: [PracticeSessionCard]) {
        self.cards = cards
    }


    // MARK: - Public API
    func applyReview(
        _ result: ReviewResult,
        settings: RepetitionSettings,
        modelContext: ModelContext
    ) throws {
        guard let currentCard else { return }

        let progress = currentCard.card.progress
        let historyEntry = ReviewHistoryEntry(
            cardIndex: currentIndex,
            progressSnapshot: progress.makeSnapshot(),
            result: result
        )

        ReviewScheduler().apply(
            result,
            to: progress,
            settings: settings
        )

        do {
            try modelContext.save()
            reviewHistory.append(historyEntry)
            advance()
        } catch {
            progress.restore(from: historyEntry.progressSnapshot)
            throw error
        }
    }

    func undo(modelContext: ModelContext) throws {
        guard
            let historyEntry = reviewHistory.last,
            cards.indices.contains(historyEntry.cardIndex)
        else {
            return
        }

        let progress = cards[historyEntry.cardIndex].card.progress
        let reviewedSnapshot = progress.makeSnapshot()

        progress.restore(from: historyEntry.progressSnapshot)

        do {
            try modelContext.save()
            reviewHistory.removeLast()
            currentIndex = historyEntry.cardIndex
            isCompleted = false
        } catch {
            progress.restore(from: reviewedSnapshot)
            throw error
        }
    }


    // MARK: - Private Methods
    private func advance() {
        if currentIndex < cards.count - 1 {
            currentIndex += 1
        } else {
            isCompleted = true
        }
    }
}
