//
//  Deck.swift
//  Flashcards
//
//  Created by Denis Svintkov on 02.07.2026.
//

import Foundation

final class Deck {
    var id = UUID()
    var title: String
    var image: String?
    
    var cards: [Card] = []
    
    
    // MARK: - Init
    
    init(title: String, image: String? = nil) {
        self.title = title
        self.image = image
    }
}
