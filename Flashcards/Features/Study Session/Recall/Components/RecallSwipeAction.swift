//
//  RecallSwipeAction.swift
//  Flashcards
//
//  Created by Denis Svintkov on 31.07.2026.
//

import SwiftUI

enum RecallSwipeAction {
    case gotIt
    case reviewAgain
    case stopReviewing

    var title: LocalizedStringKey {
        switch self {
        case .gotIt:
            "GOT IT"
        case .reviewAgain:
            "REVIEW AGAIN"
        case .stopReviewing:
            "STOP REVIEWING"
        }
    }

    var color: Color {
        switch self {
        case .gotIt:
            .green
        case .reviewAgain:
            .orange
        case .stopReviewing:
            .secondary
        }
    }
    
}
