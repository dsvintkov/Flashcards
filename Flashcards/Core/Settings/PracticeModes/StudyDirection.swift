//
//  StudyDirection.swift
//  Flashcards
//
//  Created by Denis Svintkov on 21.07.2026.
//

import Foundation

enum StudyDirection: String, Codable, CaseIterable, Identifiable {
    case frontToBack = "Front → Back"
    case backToFront = "Back → Front"
    case mixed = "Mixed"

    var id: Self { self }
}



extension StudyDirection {

    func resolveInitialSide() -> FlashcardSide {
        switch self {
        case .frontToBack:
            .front

        case .backToFront:
            .back

        case .mixed:
            Bool.random() ? .front : .back
        }
    }
    
}
