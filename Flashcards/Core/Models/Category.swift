//
//  Category.swift
//  Flashcards
//
//  Created by Denis Svintkov on 03.07.2026.
//

import Foundation

final class Category {
    var id = UUID()
    var name: String

    var decks: [Deck]

    init(name: String, decks: [Deck] = []) {
        self.name = name
        self.decks = decks
    }
}
