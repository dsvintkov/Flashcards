//
//  CardProgressSnapshot.swift
//  Flashcards
//
//  Created by Denis Svintkov on 30.07.2026.
//

import Foundation

struct CardProgressSnapshot {
    let completedIntervalCount: Int
    let isAwaitingRetry: Bool
    let totalReviews: Int
    let correctReviews: Int
    let consecutiveCorrect: Int
    let lapseCount: Int

    let lastReviewedAt: Date?
    let nextReviewAt: Date?
    let masteredAt: Date?
    let retiredAt: Date?
    let deckUpdatedAt: Date?

    init(progress: CardProgress) {
        completedIntervalCount = progress.completedIntervalCount
        isAwaitingRetry = progress.isAwaitingRetry
        totalReviews = progress.totalReviews
        correctReviews = progress.correctReviews
        consecutiveCorrect = progress.consecutiveCorrect
        lapseCount = progress.lapseCount
        lastReviewedAt = progress.lastReviewedAt
        nextReviewAt = progress.nextReviewAt
        masteredAt = progress.masteredAt
        retiredAt = progress.retiredAt
        deckUpdatedAt = progress.card?.deck.updatedAt
    }
}



extension CardProgress {
    
    func makeSnapshot() -> CardProgressSnapshot {
        CardProgressSnapshot(progress: self)
    }

    func restore(from snapshot: CardProgressSnapshot) {
        completedIntervalCount = snapshot.completedIntervalCount
        isAwaitingRetry = snapshot.isAwaitingRetry
        totalReviews = snapshot.totalReviews
        correctReviews = snapshot.correctReviews
        consecutiveCorrect = snapshot.consecutiveCorrect
        lapseCount = snapshot.lapseCount
        lastReviewedAt = snapshot.lastReviewedAt
        nextReviewAt = snapshot.nextReviewAt
        masteredAt = snapshot.masteredAt
        retiredAt = snapshot.retiredAt

        if let deckUpdatedAt = snapshot.deckUpdatedAt {
            card?.deck.updatedAt = deckUpdatedAt
        }
    }
    
}
