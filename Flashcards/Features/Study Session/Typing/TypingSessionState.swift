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

    struct AnswerCounts {
        var correct = 0
        var incorrect = 0
        var revealed = 0
    }

    private struct ReviewHistoryEntry {
        let cardIndex: Int
        let progressSnapshot: CardProgressSnapshot?
        let outcome: TypingAttemptOutcome
        let reviewResult: ReviewResult
    }
    
    
    // MARK: - Properties
    let cards: [PracticeSessionCard]
    let progressPolicy: SessionProgressPolicy

    private(set) var currentIndex = 0
    private(set) var outcome: TypingAttemptOutcome?
    private(set) var isCompleted = false

    private var reviewHistory: [ReviewHistoryEntry] = []


    var currentCard: PracticeSessionCard? {
        guard cards.indices.contains(currentIndex) else { return nil }

        return cards[currentIndex]
    }

    var nextCard: PracticeSessionCard? {
        let nextIndex = currentIndex + 1

        guard cards.indices.contains(nextIndex) else { return nil }

        return cards[nextIndex]
    }

    var displayedCardNumber: Int {
        guard !cards.isEmpty else { return 0 }

        return min(currentIndex + 1, cards.count)
    }

    var progress: Double {
        guard !cards.isEmpty else { return 0 }
        guard !isCompleted else { return 1 }

        return Double(currentIndex + 1) / Double(cards.count)
    }

    var canSubmitAnswer: Bool {
        currentCard != nil && outcome == nil && !isCompleted
    }

    var canRevealAnswer: Bool {
        canSubmitAnswer
    }

    var canAdvance: Bool {
        outcome != nil && !isCompleted
    }

    var canUndo: Bool {
        !reviewHistory.isEmpty
    }

    var answerCounts: AnswerCounts {
        reviewHistory.reduce(into: AnswerCounts()) { counts, entry in
            switch entry.outcome {
            case .correct(_):
                counts.correct += 1

            case .incorrect(_):
                counts.incorrect += 1

            case .revealed(_):
                counts.revealed += 1
            }
        }
    }

    var summary: SessionSummary {
        let counts = answerCounts

        return SessionSummary(
            mode: .typing,
            totalItemCount: reviewHistory.count,
            successfulItemCount: counts.correct,
            unsuccessfulItemCount: counts.incorrect,
            ungradedItemCount: counts.revealed
        )
    }


    // MARK: - Initialization
    init(
        cards: [PracticeSessionCard],
        progressPolicy: SessionProgressPolicy = .scheduledReview
    ) {
        self.cards = cards
        self.progressPolicy = progressPolicy
    }


    // MARK: - Public API
    func submitAnswer(
        _ enteredAnswer: String,
        settings: RepetitionSettings,
        modelContext: ModelContext
    ) throws {
        guard let currentCard, canSubmitAnswer else { return }

        let evaluation = TextAnswerEvaluator.evaluate(
            enteredAnswer: enteredAnswer,
            expectedAnswer: currentCard.expectedTextAnswer
        )
        let outcome: TypingAttemptOutcome = evaluation.isCorrect
            ? .correct(evaluation)
            : .incorrect(evaluation)
        let reviewResult: ReviewResult = evaluation.isCorrect ? .good : .again

        try recordAttempt(
            outcome,
            reviewResult: reviewResult,
            settings: settings,
            modelContext: modelContext
        )
    }

    func revealAnswer(
        settings: RepetitionSettings,
        modelContext: ModelContext
    ) throws {
        guard let currentCard, canRevealAnswer else { return }

        try recordAttempt(
            .revealed(expectedAnswer: currentCard.expectedTextAnswer),
            reviewResult: .again,
            settings: settings,
            modelContext: modelContext
        )
    }

    func advance() {
        guard canAdvance else { return }

        if currentIndex < cards.count - 1 {
            currentIndex += 1
            outcome = nil
        } else {
            isCompleted = true
        }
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

            do {
                try modelContext.save()
            } catch {
                progress.restore(from: reviewedSnapshot)
                throw error
            }
        }

        reviewHistory.removeLast()
        currentIndex = historyEntry.cardIndex
        outcome = nil
        isCompleted = false
    }


    // MARK: - Private Methods
    private func recordAttempt(
        _ outcome: TypingAttemptOutcome,
        reviewResult: ReviewResult,
        settings: RepetitionSettings,
        modelContext: ModelContext
    ) throws {
        guard let currentCard else { return }

        let progress = currentCard.card.progress
        let updatesProgress = shouldUpdateProgress(for: reviewResult)
        let historyEntry = ReviewHistoryEntry(
            cardIndex: currentIndex,
            progressSnapshot: updatesProgress ? progress.makeSnapshot() : nil,
            outcome: outcome,
            reviewResult: reviewResult
        )

        if let progressSnapshot = historyEntry.progressSnapshot {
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

        reviewHistory.append(historyEntry)
        self.outcome = outcome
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
