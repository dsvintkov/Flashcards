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
        let card: PracticeSessionCard
        let outcome: TypingAttemptOutcome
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

    var canRetryAnswer: Bool {
        guard case .incorrect = outcome else { return false }

        return !isCompleted
    }

    var missedCards: [PracticeSessionCard] {
        reviewHistory.compactMap { entry in
            switch entry.outcome {
            case .incorrect, .revealed:
                entry.card

            case .correct:
                nil
            }
        }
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
            ungradedItemCount: counts.revealed,
            accuracyItemCount: reviewHistory.count
        )
    }


    // MARK: - Initialization
    init(
        cards: [PracticeSessionCard],
        progressPolicy: SessionProgressPolicy = .scheduledReview
    ) {
        precondition(
            !cards.isEmpty,
            "TypingSessionState requires at least one card"
        )

        self.cards = cards
        self.progressPolicy = progressPolicy
    }


    // MARK: - Public API
    func submitAnswer(_ enteredAnswer: String) {
        guard let currentCard, canSubmitAnswer else { return }

        let evaluation = TextAnswerEvaluator.evaluate(
            enteredAnswer: enteredAnswer,
            expectedAnswer: currentCard.expectedTextAnswer,
            allowsOmittingLeadingTo: currentCard.allowsOmittingLeadingTo
        )
        let outcome: TypingAttemptOutcome = evaluation.isCorrect
            ? .correct(evaluation)
            : .incorrect(evaluation)
        self.outcome = outcome
    }

    func revealAnswer() {
        guard let currentCard, canRevealAnswer else { return }

        outcome = .revealed(
            expectedAnswer: currentCard.expectedTextAnswer
        )
    }

    func retryAnswer() {
        guard canRetryAnswer else { return }

        outcome = nil
    }

    func advance(
        settings: RepetitionSettings,
        modelContext: ModelContext
    ) throws {
        guard let outcome, canAdvance else { return }

        try recordAttempt(
            outcome,
            reviewResult: reviewResult(for: outcome),
            settings: settings,
            modelContext: modelContext
        )

        if currentIndex < cards.count - 1 {
            currentIndex += 1
            self.outcome = nil
        } else {
            isCompleted = true
        }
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
            ReviewHistoryEntry(
                card: currentCard,
                outcome: outcome
            )
        )
    }

    private func reviewResult(for outcome: TypingAttemptOutcome) -> ReviewResult {
        switch outcome {
        case .correct:
            .good

        case .incorrect, .revealed:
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
