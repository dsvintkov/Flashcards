//
//  CardProgress.swift
//  Flashcards
//
//  Created by Denis Svintkov on 27.07.2026.
//

import Foundation
import SwiftData

@Model
final class CardProgress {
    var card: Card?

    /// Number of regular repetition intervals successfully completed.
    var completedIntervalCount = 0
    /// Distinguishes a short retry from a regular repetition interval.
    var isAwaitingRetry = false
    var totalReviews = 0
    var correctReviews = 0
    var consecutiveCorrect = 0
    var lapseCount = 0

    var lastReviewedAt: Date?
    var nextReviewAt: Date?
    var masteredAt: Date?
    var retiredAt: Date?

    var status: StudyStatus {
        if retiredAt != nil { return .retired }

        if masteredAt != nil { return .mastered }

        if totalReviews == 0 { return .new }

        return .inProgress
    }


    // MARK: - Initialization
    init() {}

}



extension CardProgress {

    func reset() {
        completedIntervalCount = 0
        isAwaitingRetry = false

        totalReviews = 0
        correctReviews = 0
        consecutiveCorrect = 0
        lapseCount = 0

        lastReviewedAt = nil
        nextReviewAt = nil
        masteredAt = nil
        retiredAt = nil
    }
    
}



enum StudyStatus {
    case new
    case inProgress
    case mastered
    case retired
}
