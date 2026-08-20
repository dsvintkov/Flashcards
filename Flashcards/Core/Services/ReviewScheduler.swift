//
//  ReviewScheduler.swift
//  Flashcards
//
//  Created by Denis Svintkov on 27.07.2026.
//

import Foundation

// MARK: - Review Result

enum ReviewResult {
    case again
    case good
    case retire
}



// MARK: - Configuration

struct ReviewSchedulerConfiguration {
    let retryIntervalInMinutes: Int

    nonisolated init(retryIntervalInMinutes: Int = 10) {
        self.retryIntervalInMinutes = max(1, retryIntervalInMinutes)
    }
}



// MARK: - Repetition Schedule Snapshot

@MainActor
struct RepetitionScheduleSnapshot {
    private struct ProgressState {
        let progress: CardProgress
        let completedIntervalCount: Int
        let nextReviewAt: Date?
    }

    private struct DeckState {
        let deck: Deck
        let updatedAt: Date
    }

    private let progressStates: [ProgressState]
    private let deckStates: [DeckState]

    fileprivate init(cards: [Card]) {
        progressStates = cards.map { card in
            ProgressState(
                progress: card.progress,
                completedIntervalCount: card.progress.completedIntervalCount,
                nextReviewAt: card.progress.nextReviewAt
            )
        }

        var capturedDeckIDs = Set<UUID>()
        deckStates = cards.compactMap { card in
            let deck = card.deck

            guard capturedDeckIDs.insert(deck.id).inserted else {
                return nil
            }

            return DeckState(deck: deck, updatedAt: deck.updatedAt)
        }
    }

    func restore() {
        for state in progressStates {
            state.progress.completedIntervalCount = state.completedIntervalCount
            state.progress.nextReviewAt = state.nextReviewAt
        }

        for state in deckStates {
            state.deck.updatedAt = state.updatedAt
        }
    }
    
}



// MARK: - Review Scheduler

@MainActor
struct ReviewScheduler {
    let configuration: ReviewSchedulerConfiguration
    
    
    // MARK: - Initialization
    init(configuration: ReviewSchedulerConfiguration = .init()) {
        self.configuration = configuration
    }


    // MARK: - Public API
    func apply(
        _ result: ReviewResult,
        to progress: CardProgress,
        settings: RepetitionSettings,
        at date: Date = .now
    ) {
        if case .retire = result {
            retire(progress, at: date)
            return
        }

        guard progress.retiredAt == nil else { return }

        switch result {
        case .again:
            applyFailure(to: progress, settings: settings, at: date)

        case .good:
            applySuccess(to: progress, settings: settings, at: date)

        case .retire:
            break
        }
    }

    func reschedule(
        cards: [Card],
        forIntervalAt intervalIndex: Int,
        intervalInMinutes: Int,
        at date: Date = .now
    ) -> RepetitionScheduleSnapshot {
        let cardsToReschedule = cards.filter { card in
            let progress = card.progress

            return progress.retiredAt == nil
                && progress.masteredAt == nil
                && progress.totalReviews > 0
                && !progress.isAwaitingRetry
                && progress.completedIntervalCount == intervalIndex
                && progress.lastReviewedAt != nil
        }
        let snapshot = RepetitionScheduleSnapshot(cards: cardsToReschedule)
        let interval = TimeInterval(max(1, intervalInMinutes) * 60)

        for card in cardsToReschedule {
            guard let lastReviewedAt = card.progress.lastReviewedAt else {
                continue
            }

            card.progress.nextReviewAt = lastReviewedAt.addingTimeInterval(interval)
            card.deck.updatedAt = date
        }

        return snapshot
    }

    func normalize(
        cards: [Card],
        forStageCount stageCount: Int,
        intervalsInMinutes: [Int],
        at date: Date = .now
    ) -> RepetitionScheduleSnapshot {
        guard !intervalsInMinutes.isEmpty else {
            return RepetitionScheduleSnapshot(cards: [])
        }

        let normalizedStageCount = min(
            max(1, stageCount),
            intervalsInMinutes.count
        )
        let lastIntervalIndex = normalizedStageCount - 1
        let cardsToNormalize = cards.filter { card in
            let progress = card.progress

            guard progress.retiredAt == nil else { return false }

            if progress.masteredAt != nil {
                return progress.completedIntervalCount != normalizedStageCount
            }

            return progress.totalReviews > 0
                && (
                    progress.completedIntervalCount < 0
                        || progress.completedIntervalCount > lastIntervalIndex
                )
        }
        let snapshot = RepetitionScheduleSnapshot(cards: cardsToNormalize)

        for card in cardsToNormalize {
            let progress = card.progress

            if progress.masteredAt != nil {
                progress.completedIntervalCount = normalizedStageCount
            } else {
                progress.completedIntervalCount = min(
                    max(0, progress.completedIntervalCount),
                    lastIntervalIndex
                )

                if
                    !progress.isAwaitingRetry,
                    let lastReviewedAt = progress.lastReviewedAt
                {
                    let interval = TimeInterval(
                        intervalsInMinutes[progress.completedIntervalCount] * 60
                    )

                    progress.nextReviewAt = lastReviewedAt.addingTimeInterval(interval)
                }
            }

            card.deck.updatedAt = date
        }

        return snapshot
    }
    
}



// MARK: - Review Transitions

private extension ReviewScheduler {
    
    func applySuccess(to progress: CardProgress, settings: RepetitionSettings, at date: Date) {
        let intervals = activeIntervals(from: settings)

        guard !intervals.isEmpty else { return }

        updateDeckDate(for: progress, at: date)

        let wasNew = progress.totalReviews == 0
        let wasAwaitingRetry = progress.isAwaitingRetry

        progress.totalReviews += 1
        progress.correctReviews += 1
        progress.consecutiveCorrect += 1
        progress.lastReviewedAt = date
        progress.isAwaitingRetry = false

        if progress.masteredAt != nil {
            scheduleMasteredCard(progress, intervals: intervals, at: date)
            return
        }

        progress.completedIntervalCount = min(
            max(0, progress.completedIntervalCount),
            intervals.count
        )

        if wasNew || wasAwaitingRetry {
            scheduleCurrentInterval(for: progress, intervals: intervals, at: date)

            return
        }

        progress.completedIntervalCount += 1

        if progress.completedIntervalCount >= intervals.count {
            master(progress, intervals: intervals, at: date)
        } else {
            scheduleCurrentInterval(for: progress, intervals: intervals, at: date)
        }
    }

    func applyFailure(to progress: CardProgress, settings: RepetitionSettings, at date: Date) {
        let intervals = activeIntervals(from: settings)

        guard !intervals.isEmpty else { return }

        updateDeckDate(for: progress, at: date)

        let wasLearned = progress.completedIntervalCount > 0 || progress.masteredAt != nil

        progress.totalReviews += 1
        progress.consecutiveCorrect = 0
        progress.lastReviewedAt = date
        progress.isAwaitingRetry = true

        if wasLearned {
            progress.lapseCount += 1
        }

        if progress.masteredAt != nil {
            progress.completedIntervalCount = max(0, intervals.count - 1)
            progress.masteredAt = nil
        } else {
            progress.completedIntervalCount = min(
                max(0, progress.completedIntervalCount),
                intervals.count - 1
            )
        }

        progress.nextReviewAt = reviewDate(after: configuration.retryIntervalInMinutes, from: date)
    }
    
}



// MARK: - Lifecycle Transitions

private extension ReviewScheduler {
    
    func master(_ progress: CardProgress, intervals: [Int], at date: Date) {
        progress.completedIntervalCount = intervals.count
        progress.masteredAt = date
        
        let multiplier = Int.random(in: 1...6)
        let interval = intervals[intervals.count - 1] * multiplier
        
        progress.nextReviewAt = reviewDate(after: interval, from: date)
    }
    
    func retire(_ progress: CardProgress, at date: Date) {
        updateDeckDate(for: progress, at: date)
        progress.retiredAt = date
        progress.isAwaitingRetry = false
        progress.nextReviewAt = nil
    }

    func updateDeckDate(for progress: CardProgress, at date: Date) {
        progress.card?.deck.updatedAt = date
    }
    
}



// MARK: - Scheduling

private extension ReviewScheduler {
    
    private func scheduleCurrentInterval(for progress: CardProgress, intervals: [Int], at date: Date) {
        let intervalIndex = min(progress.completedIntervalCount, intervals.count - 1)

        progress.nextReviewAt = reviewDate(after: intervals[intervalIndex], from: date)
    }
    
    private func scheduleMasteredCard(_ progress: CardProgress, intervals: [Int], at date: Date) {
        let multiplier = Int.random(in: 1...6)
        let interval = intervals[intervals.count - 1] * multiplier
        
        progress.nextReviewAt = reviewDate(after: interval, from: date)
    }
    
}



// MARK: - Interval Calculations

private extension ReviewScheduler {
    
    private func activeIntervals(from settings: RepetitionSettings) -> [Int] {
        Array(settings.intervalsInMinutes.prefix(settings.stageCount))
    }

    private func reviewDate(after minutes: Int, from date: Date) -> Date {
        date.addingTimeInterval(TimeInterval(minutes) * 60)
    }
    
}
