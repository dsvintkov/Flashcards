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
    let repeatMasteredCards: Bool

    nonisolated init(retryIntervalInMinutes: Int = 10, repeatMasteredCards: Bool = true) {
        self.retryIntervalInMinutes = max(1, retryIntervalInMinutes)
        self.repeatMasteredCards = repeatMasteredCards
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
    
}



// MARK: - Review Transitions

private extension ReviewScheduler {
    
    func applySuccess(to progress: CardProgress, settings: RepetitionSettings, at date: Date) {
        let intervals = activeIntervals(from: settings)

        guard !intervals.isEmpty else { return }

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

        if configuration.repeatMasteredCards {
            let lastIntervalMultiplier = Int.random(in: 1...6)
            progress.nextReviewAt = reviewDate(after: intervals[intervals.count - 1] * lastIntervalMultiplier, from: date)
        } else {
            progress.nextReviewAt = nil
        }
    }
    
    func retire(_ progress: CardProgress,at date: Date) {
        progress.retiredAt = date
        progress.isAwaitingRetry = false
        progress.nextReviewAt = nil
    }
    
}



// MARK: - Scheduling

private extension ReviewScheduler {
    
    private func scheduleCurrentInterval(for progress: CardProgress, intervals: [Int], at date: Date) {
        let intervalIndex = min(progress.completedIntervalCount, intervals.count - 1)

        progress.nextReviewAt = reviewDate(after: intervals[intervalIndex], from: date)
    }
    
    private func scheduleMasteredCard(_ progress: CardProgress, intervals: [Int], at date: Date) {
        guard configuration.repeatMasteredCards else {
            progress.nextReviewAt = nil
            return
        }
        
        let lastIntervalMultiplier = Int.random(in: 1...6)
        progress.nextReviewAt = reviewDate(after: intervals[intervals.count - 1] * lastIntervalMultiplier, from: date)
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
