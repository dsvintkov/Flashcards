//
//  PracticeMode.swift
//  Flashcards
//
//  Created by Denis Svintkov on 28.07.2026.
//

import Foundation

enum PracticeMode: CaseIterable, Hashable, Identifiable {
    case recall
    case typing
    case matching
    case multipleChoice

    var id: Self { self }

    var title: String {
        switch self {
        case .recall:
            "Recall"
        case .typing:
            "Type Answer"
        case .matching:
            "Match"
        case .multipleChoice:
            "Multiple Choice"
        }
    }

    var systemImage: String {
        switch self {
        case .recall:
            "brain"
        case .typing:
            "keyboard"
        case .matching:
            "square.grid.2x2"
        case .multipleChoice:
            "checkmark.circle"
        }
    }
}



extension PracticeModesSettings {

    func cardsPerSession(for mode: PracticeMode) -> Int {
        switch mode {
        case .recall:
            recall.cardsPerSession
        case .typing:
            typing.cardsPerSession
        case .matching:
            matching.cardsPerSession
        case .multipleChoice:
            multipleChoice.cardsPerSession
        }
    }

    func isEnabled(_ mode: PracticeMode) -> Bool {
        switch mode {
        case .recall:
            true
        case .typing:
            typing.isEnabled
        case .matching:
            matching.isEnabled
        case .multipleChoice:
            multipleChoice.isEnabled
        }
    }

    func direction(for mode: PracticeMode) -> StudyDirection? {
        switch mode {
        case .recall:
            recall.direction
        case .typing:
            typing.direction
        case .matching:
            nil
        case .multipleChoice:
            multipleChoice.direction
        }
    }
    
}
