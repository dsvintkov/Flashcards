//
//  MultipleChoiceSessionState.swift
//  Flashcards
//
//  Created by Codex on 11.08.2026.
//

import Foundation
import Observation
import SwiftData

enum MultipleChoiceAttemptOutcome: Equatable {
    case correct
    case incorrect
    case revealed
}



@MainActor
@Observable
final class MultipleChoiceSessionState {

    struct AnswerCounts {
        var correct = 0
        var incorrect = 0
        var revealed = 0
    }

    private struct ReviewHistoryEntry {
        let card: PracticeSessionCard
        let outcome: MultipleChoiceAttemptOutcome
    }


    // MARK: - Properties
    let cards: [PracticeSessionCard]
    let optionPool: [Card]
    let optionCount: Int
    let progressPolicy: SessionProgressPolicy
    let questions: [MultipleChoiceQuestion]

    private(set) var currentIndex = 0
    private(set) var selectedOptionID: UUID?
    private(set) var outcome: MultipleChoiceAttemptOutcome?
    private(set) var isCompleted = false

    private var reviewHistory: [ReviewHistoryEntry] = []

    var currentQuestion: MultipleChoiceQuestion? {
        guard questions.indices.contains(currentIndex) else { return nil }

        return questions[currentIndex]
    }

    var displayedQuestionNumber: Int {
        guard !questions.isEmpty else { return 0 }

        return min(currentIndex + 1, questions.count)
    }

    var progress: Double {
        guard !questions.isEmpty else { return 0 }
        guard !isCompleted else { return 1 }

        return Double(currentIndex + 1) / Double(questions.count)
    }

    var canAnswer: Bool {
        currentQuestion != nil && outcome == nil && !isCompleted
    }

    var isAnswerRevealed: Bool {
        outcome != nil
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
            case .correct:
                counts.correct += 1

            case .incorrect:
                counts.incorrect += 1

            case .revealed:
                counts.revealed += 1
            }
        }
    }

    var summary: SessionSummary {
        let counts = answerCounts

        return SessionSummary(
            mode: .multipleChoice,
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
        optionPool: [Card],
        optionCount: Int,
        progressPolicy: SessionProgressPolicy = .scheduledReview
    ) {
        precondition(
            !cards.isEmpty,
            "MultipleChoiceSessionState requires at least one card"
        )

        self.cards = cards
        self.optionPool = optionPool
        self.optionCount = optionCount
        self.progressPolicy = progressPolicy
        questions = MultipleChoiceQuestionFactory.makeQuestions(
            from: cards,
            optionPool: optionPool,
            optionCount: optionCount
        )
    }


    // MARK: - Public API
    func selectOption(id: UUID) {
        guard
            canAnswer,
            let currentQuestion,
            currentQuestion.options.contains(where: { $0.id == id })
        else { return }

        selectedOptionID = id
        outcome = id == currentQuestion.correctOptionID
            ? .correct
            : .incorrect
    }

    func revealAnswer() {
        guard canAnswer else { return }

        selectedOptionID = nil
        outcome = .revealed
    }

    func advance(
        settings: RepetitionSettings,
        modelContext: ModelContext
    ) throws {
        guard let outcome, !isCompleted else { return }

        try recordAttempt(
            outcome,
            reviewResult: reviewResult(for: outcome),
            settings: settings,
            modelContext: modelContext
        )

        selectedOptionID = nil
        self.outcome = nil

        if currentIndex < questions.count - 1 {
            currentIndex += 1
        } else {
            isCompleted = true
        }
    }


    // MARK: - Private Methods
    private func recordAttempt(
        _ outcome: MultipleChoiceAttemptOutcome,
        reviewResult: ReviewResult,
        settings: RepetitionSettings,
        modelContext: ModelContext
    ) throws {
        guard let currentQuestion else { return }

        let sessionCard = currentQuestion.sessionCard
        let progress = sessionCard.card.progress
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
                card: sessionCard,
                outcome: outcome
            )
        )
    }

    private func reviewResult(
        for outcome: MultipleChoiceAttemptOutcome
    ) -> ReviewResult {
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
