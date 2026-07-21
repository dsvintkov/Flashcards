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
